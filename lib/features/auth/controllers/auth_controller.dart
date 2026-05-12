import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_auth/local_auth.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/services/notification_service.dart';
import 'package:sashlive/core/services/monitoring_service.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthController extends GetxController {
  GoogleSignIn? _googleSignIn;
  fb_auth.FirebaseAuth? _firebaseAuth;
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  final Rx<ParseUser?> parseUser = Rx<ParseUser?>(null);
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isInitialAuthChecked = false.obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  // Lockout logic
  final RxInt failedAttempts = 0.obs;
  final RxBool isLockedOut = false.obs;
  final RxInt lockoutSecondsRemaining = 0.obs;

  // OTP expiry
  final RxInt otpExpirySeconds = 0.obs;
  final RxBool canResendOtp = false.obs;

  // Biometric authentication
  final RxBool isBiometricAvailable = false.obs;
  final RxBool isBiometricEnabled = false.obs;

  bool get _isMock => MockService.enabled;
  bool get _isFirebaseReady => !_isMock && _firebaseAuth != null;

  @override
  void onInit() {
    super.onInit();
    if (_isMock) {
      // In mock mode, sync with MockService user
      final mock = Get.find<MockService>();
      currentUser.bindStream(mock.currentUser.stream);
      // For mock, we consider it checked immediately or after first emission
      isInitialAuthChecked.value = true;
    } else {
      try {
        _firebaseAuth = fb_auth.FirebaseAuth.instance;
      } catch (_) {
        _firebaseAuth = null;
      }

      // Use the factory for GoogleSignIn, providing client IDs for Web/iOS compatibility
      _googleSignIn = GoogleSignIn(
        clientId: const String.fromEnvironment('GOOGLE_CLIENT_ID', 
          defaultValue: 'sashlive-mock.apps.googleusercontent.com',
        ),
        serverClientId: const String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID', 
          defaultValue: 'sashlive-mock.apps.googleusercontent.com',
        ),
      );

      // Check Parse user on init
      _checkParseUser();
    }
    _checkBiometricAvailability();
    _loadBiometricPreference();
  }

  /// Check if a Parse user is already logged in
  Future<void> _checkParseUser() async {
    parseUser.value = await ParseUser.currentUser() as ParseUser?;
    if (parseUser.value != null) {
      _loadUserData(parseUser.value!.objectId!);
    } else {
      isInitialAuthChecked.value = true;
      Get.offAllNamed(AppRoutes.login);
    }
  }

  Future<void> _loadUserData(String uid) async {
    try {
      final query = QueryBuilder<ParseObject>(ParseObject('User'))
        ..whereEqualTo('objectId', uid);

      final List<ParseObject> results = await query.find();
      if (results.isNotEmpty) {
        final data = results.first;
        final userMap = <String, dynamic>{
          'uid': data.objectId,
          ...data.toJson(),
        };
        currentUser.value = UserModel.fromMap(userMap);
        isInitialAuthChecked.value = true;

        // Track user in Monitoring
        Get.find<MonitoringService>().setUser(
          currentUser.value!.uid,
          email: currentUser.value!.email,
          name: currentUser.value!.username,
          extra: {
            'displayName': currentUser.value!.displayName,
            'coins': currentUser.value!.coins,
            'level': currentUser.value!.level,
          },
        );

        final token = await Get.find<NotificationService>().getToken();
        if (token != null) {
          final user = parseUser.value;
          if (user != null) {
            user.set('fcmToken', token);
            await user.save();
          }
        }

        final user = parseUser.value;
        if (user != null) {
          user.set('isOnline', true);
          user.set('lastSeen', DateTime.now());
          await user.save();
        }

        Get.offAllNamed(AppRoutes.main);
      } else {
        Get.offAllNamed(AppRoutes.profileSetup);
      }
    } catch (e, s) {
      debugPrint('[AuthController] _loadUserData error: $e\n$s');
      Get.find<MonitoringService>()
          .reportError(e, s, hint: 'load_user_data_failed');

      // Always mark auth as checked so the splash screen doesn't hang
      // indefinitely when Parse is unreachable.
      isInitialAuthChecked.value = true;
      error.value = 'Connection lost. Please try again.';
    }
  }

  Future<void> loginWithEmail(String email, String password) async {
    if (isLockedOut.value) {
      error.value =
          'Too many failed attempts. Please wait ${lockoutSecondsRemaining.value}s';
      return;
    }

    if (_isMock) {
      final success =
          await Get.find<MockService>().loginWithEmail(email, password);
      if (!success) {
        _handleFailedAttempt();
      } else {
        _resetFailedAttempts();
      }
      return;
    }
    try {
      isLoading.value = true;
      error.value = '';

      if (_isFirebaseReady) {
        await _firebaseAuth!.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }

      final user = ParseUser(email, password, email);
      final response = await user.login();

      if (response.success && response.result != null) {
        parseUser.value = response.result;
        _resetFailedAttempts();
        await _loadUserData(parseUser.value!.objectId!);
      } else {
        error.value = response.error?.message ?? 'Login failed';
        _handleFailedAttempt();
      }
    } catch (e) {
      error.value = _getAuthError(e.toString());
      _handleFailedAttempt();
    } finally {
      isLoading.value = false;
    }
  }

  /// Handle failed login attempt and trigger lockout if needed
  void _handleFailedAttempt() {
    failedAttempts.value++;
    if (failedAttempts.value >= 3) {
      _triggerLockout();
    }
  }

  /// Reset failed attempts counter
  void _resetFailedAttempts() {
    failedAttempts.value = 0;
  }

  /// Trigger 60-second lockout
  void _triggerLockout() {
    isLockedOut.value = true;
    lockoutSecondsRemaining.value = 60;

    // Countdown timer
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (lockoutSecondsRemaining.value > 0) {
        lockoutSecondsRemaining.value--;
        return true;
      } else {
        isLockedOut.value = false;
        failedAttempts.value = 0;
        return false;
      }
    });
  }

  Future<void> loginWithGoogle() async {
    if (_isMock) {
      await Get.find<MockService>().loginWithGoogle();
      return;
    }
    try {
      isLoading.value = true;
      error.value = '';
      final googleUser = await _googleSignIn!.signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;
      final String? accessToken = googleAuth.accessToken;

      if (_isFirebaseReady && idToken != null && accessToken != null) {
        final credential = fb_auth.GoogleAuthProvider.credential(
          idToken: idToken,
          accessToken: accessToken,
        );
        await _firebaseAuth!.signInWithCredential(credential);
      }

      // Create Parse user with Google credentials
      // NOTE: Using email as username is intentional for Parse Server OAuth
      // integration. The password field is set to the Google ID (not email)
      // to avoid using a guessable value. Full OAuth token linking requires
      // a custom Parse Cloud Function — replace this with proper
      // ParseUser.loginWith('google', {...}) once the Cloud Function is ready.

      final user = ParseUser(
        googleUser.email,
        googleUser.id, // Use Google ID as password — not the email
        googleUser.email,
      );

      var response = await user.login();
      if (!response.success) {
        user.set('googleId', googleUser.id);
        user.set('displayName', googleUser.displayName);
        user.set('photoUrl', googleUser.photoUrl);
        response = await user.signUp();
      }

      if (response.success && response.result != null) {
        parseUser.value = response.result as ParseUser;
        await _loadUserData(parseUser.value!.objectId!);
      } else {
        error.value = response.error?.message ?? 'Google login failed';
      }
    } catch (e) {
      error.value = 'Google login error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithFacebook() async {
    if (_isMock) {
      await Get.find<MockService>().loginWithFacebook();
      return;
    }
    try {
      isLoading.value = true;
      error.value = '';
      final LoginResult result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.success) {
        final userData = await FacebookAuth.instance.getUserData();

        final user = ParseUser(
          userData['email'] ?? userData['id'] ?? '',
          userData['email'] ?? userData['id'] ?? '',
          userData['email'] ?? userData['id'] ?? '',
        );

        var response = await user.login();
        if (!response.success) {
          user.set('facebookId', userData['id']);
          user.set('displayName', userData['name']);
          final picture = userData['picture'];
          final pictureUrl = (picture is Map)
              ? ((picture['data'] as Map?)?['url'] as String?)
              : null;
          if (pictureUrl != null) user.set('photoUrl', pictureUrl);
          response = await user.signUp();
        }

        if (response.success && response.result != null) {
          parseUser.value = response.result as ParseUser;
          await _loadUserData(parseUser.value!.objectId!);
        } else {
          error.value = response.error?.message ?? 'Facebook login failed';
        }
      }
    } catch (e) {
      error.value = 'Facebook login error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithApple() async {
    if (_isMock) {
      await Get.find<MockService>().loginWithApple();
      return;
    }

    // Apple Sign-In is only available on native iOS (not web)
    if (kIsWeb || !Platform.isIOS) {
      error.value = 'Apple Sign-In is only available on iOS';
      return;
    }

    try {
      isLoading.value = true;
      error.value = '';

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final user = ParseUser(
        credential.email ?? credential.userIdentifier ?? '',
        credential.email ?? credential.userIdentifier ?? '',
        credential.email ?? credential.userIdentifier ?? '',
      );

      var response = await user.login();
      if (!response.success) {
        user.set('appleId', credential.userIdentifier);
        user.set('displayName', credential.givenName ?? '');
        response = await user.signUp();
      }

      if (response.success && response.result != null) {
        parseUser.value = response.result as ParseUser;
        await _loadUserData(parseUser.value!.objectId!);
      } else {
        error.value = response.error?.message ?? 'Apple login failed';
      }
    } catch (e) {
      error.value = 'Apple Sign-In failed: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginAsGuest() async {
    if (_isMock) {
      await Get.find<MockService>().loginAsGuest();
      return;
    }
    try {
      isLoading.value = true;
      error.value = '';

      // Standard Parse Anonymous Login
      final response = await ParseUser(null, null, null).loginAnonymous();

      if (response.success && response.result != null) {
        parseUser.value = response.result;
        // Check if user has profile data, otherwise go to setup or default
        await _loadUserData(parseUser.value!.objectId!);
      } else {
        // Fallback: If anonymous login is disabled on server, we can't do much
        // but we'll try to show a better error
        error.value = response.error?.message ??
            'Guest login failed. Anonymous login might be disabled on server.';
      }
    } catch (e) {
      error.value = 'Guest login error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithPhone(String phone, Function(String) onCodeSent) async {
    if (_isMock) {
      await Get.find<MockService>().sendOtp(phone);
      onCodeSent('mock_verification_id');
      _startOtpTimer();
      return;
    }
    try {
      isLoading.value = true;
      error.value = '';

      // For Parse with Back4App, we call the Cloud Code function we just deployed
      final params = {'phoneNumber': phone};
      final response =
          await ParseCloudFunction('sendOtp').execute(parameters: params);

      if (response.success && response.result != null) {
        onCodeSent(phone); // Use phone as verification ID for Parse
        _startOtpTimer();
      } else {
        error.value = response.error?.message ?? 'Failed to send OTP';
      }
    } catch (e) {
      error.value = 'Phone verification error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  /// Start 5-minute OTP expiry countdown
  void _startOtpTimer() {
    otpExpirySeconds.value = 300; // 5 minutes
    canResendOtp.value = false;

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (otpExpirySeconds.value > 0) {
        otpExpirySeconds.value--;
        // Allow resend after 60 seconds
        if (otpExpirySeconds.value == 240) {
          canResendOtp.value = true;
        }
        return true;
      } else {
        canResendOtp.value = true;
        return false;
      }
    });
  }

  /// Resend OTP
  Future<void> resendOtp(String phone, Function(String) onCodeSent) async {
    if (!canResendOtp.value) {
      error.value = 'Please wait before resending OTP';
      return;
    }
    await loginWithPhone(phone, onCodeSent);
  }

  Future<void> verifyOtp(String verificationId, String otp) async {
    if (_isMock) {
      final success = await Get.find<MockService>().verifyOtp('', otp);
      if (!success) {
        error.value = 'Invalid OTP';
      }
      return;
    }
    try {
      isLoading.value = true;
      error.value = '';

      // Call Parse Cloud Code function to verify OTP
      final params = {'phoneNumber': verificationId, 'otp': otp};
      final response =
          await ParseCloudFunction('verifyOtp').execute(parameters: params);

      if (response.success && response.result != null) {
        // Create or login user with phone
        // In a real app, the verifyOtp function would return a session token
        final String sessionToken = response.result['token'] ?? '';
        final userResponse =
            await ParseUser.getCurrentUserFromServer(sessionToken);

        if (userResponse != null && userResponse.success) {
          parseUser.value = userResponse.result;
          await _loadUserData(parseUser.value!.objectId!);
        } else {
          error.value = 'Failed to login after verification';
        }
      } else {
        error.value = response.error?.message ?? 'Invalid OTP';
      }
    } catch (e) {
      error.value = 'OTP verification error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> registerWithEmail(String email, String password) async {
    if (_isMock) {
      await Get.find<MockService>().register(email, password);
      return;
    }
    try {
      isLoading.value = true;
      error.value = '';

      if (_isFirebaseReady) {
        await _firebaseAuth!.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }

      final user = ParseUser(email, password, email);
      final response = await user.signUp();

      if (response.success && response.result != null) {
        parseUser.value = response.result;
        Get.offAllNamed(AppRoutes.profileSetup);
      } else {
        error.value = response.error?.message ?? 'Registration failed';
      }
    } catch (e) {
      error.value = _getAuthError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createUserProfile(UserModel user) async {
    if (_isMock) {
      Get.find<MockService>().currentUser.value = user;
      Get.offAllNamed(AppRoutes.main);
      return;
    }
    try {
      isLoading.value = true;

      final parseUser = await ParseUser.currentUser() as ParseUser?;
      if (parseUser == null) {
        error.value = 'No logged in user found';
        return;
      }

      // Update the current Parse user instead of creating a new object
      parseUser.set('displayName', user.displayName);
      parseUser.set('photoUrl', user.photoUrl);
      parseUser.set('bio', user.bio);
      parseUser.set('location', user.location);
      parseUser.set('gender', user.gender);
      parseUser.set('birthDate', user.birthDate);
      parseUser.set('isOnline', true);
      parseUser.set('lastSeen', DateTime.now());

      final response = await parseUser.save();
      if (response.success) {
        currentUser.value = user;
        Get.offAllNamed(AppRoutes.main);
      } else {
        error.value = response.error?.message ?? 'Failed to update profile';
      }
    } catch (e, s) {
      debugPrint('[AuthController] createUserProfile error: $e\n$s');
      if (!MockService.enabled) {
        try {
          if (Sentry.isEnabled) {
            Sentry.captureException(e, stackTrace: s);
          }
        } catch (_) {}
      }
      error.value = 'Connection lost. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> forgotPassword(String email) async {
    if (_isMock) {
      Get.snackbar('Success', 'Password reset email sent (mock)');
      return;
    }
    try {
      isLoading.value = true;
      error.value = '';

      final user = ParseUser(null, null, email);
      final response = await user.requestPasswordReset();

      if (response.success) {
        Get.snackbar('Success', 'Password reset email sent');
      } else {
        error.value =
            response.error?.message ?? 'Failed to send password reset email';
      }
    } catch (e) {
      error.value = 'Error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    if (_isMock) {
      currentUser.value = null;
      Get.find<MockService>().signOut();
      return;
    }
    try {
      final user = await ParseUser.currentUser() as ParseUser?;
      if (user != null) {
        user.set('isOnline', false);
        user.set('lastSeen', DateTime.now());
        await user.save();
      }

      // Sign out from all providers
      try {
        await _googleSignIn?.signOut();
      } catch (_) {}
      try {
        await FacebookAuth.instance.logOut();
      } catch (_) {}
      try {
        await _firebaseAuth?.signOut();
      } catch (_) {}

      // Logout from Parse
      final response = await (await ParseUser.currentUser())?.logout();

      if (response?.success ?? false) {
        parseUser.value = null;
        currentUser.value = null;
        Get.find<MonitoringService>().clearUser();
        Get.offAllNamed(AppRoutes.login);
      } else {
        throw Exception('Failed to logout from Parse');
      }
    } catch (e) {
      error.value = e.toString();
      // Even on error, force navigation to login so the user isn't stuck
      currentUser.value = null;
      Get.offAllNamed(AppRoutes.login);
    }
  }

  String _getAuthError(String code) {
    if (code.contains('user-not-found') || code.contains('invalid-email')) {
      return 'No user found with this email';
    } else if (code.contains('wrong-password') ||
        code.contains('invalid-password')) {
      return 'Incorrect password';
    } else if (code.contains('email-already-in-use')) {
      return 'Email already in use';
    } else if (code.contains('invalid-email')) {
      return 'Invalid email address';
    } else if (code.contains('weak-password')) {
      return 'Password is too weak';
    } else if (code.contains('network') || code.contains('Network')) {
      return 'Network error. Check your connection';
    } else if (code.contains('too-many')) {
      return 'Too many attempts. Try again later';
    } else {
      return 'Authentication failed. Please try again';
    }
  }

  // ── Biometric Authentication Methods ──────────────────────────────────────

  /// Check if biometric authentication is available on the device
  Future<void> _checkBiometricAvailability() async {
    try {
      final bool canCheck = await _localAuth.canCheckBiometrics;
      final bool isDeviceSupported = await _localAuth.isDeviceSupported();
      isBiometricAvailable.value = canCheck || isDeviceSupported;

      if (isBiometricAvailable.value) {
        final List<BiometricType> availableBiometrics =
            await _localAuth.getAvailableBiometrics();
        // Check if face or fingerprint is available
        isBiometricAvailable.value = availableBiometrics.isNotEmpty;
      }
    } catch (e) {
      isBiometricAvailable.value = false;
    }
  }

  /// Load biometric enabled preference from secure storage
  Future<void> _loadBiometricPreference() async {
    try {
      final String? enabled =
          await _secureStorage.read(key: 'biometric_enabled');
      isBiometricEnabled.value = enabled == 'true';
    } catch (e) {
      isBiometricEnabled.value = false;
    }
  }

  /// Enable or disable biometric authentication
  Future<bool> setBiometricEnabled(bool enabled) async {
    try {
      if (enabled && !isBiometricAvailable.value) {
        error.value = 'Biometric authentication is not available';
        return false;
      }

      if (enabled) {
        // Test biometric authentication before enabling
        final bool authenticated = await authenticateWithBiometric();
        if (!authenticated) {
          error.value = 'Biometric authentication failed';
          return false;
        }
      }

      await _secureStorage.write(
        key: 'biometric_enabled',
        value: enabled.toString(),
      );
      isBiometricEnabled.value = enabled;
      return true;
    } catch (e) {
      error.value = 'Failed to update biometric settings: ${e.toString()}';
      return false;
    }
  }

  /// Authenticate using biometric (face/fingerprint)
  Future<bool> authenticateWithBiometric() async {
    if (_isMock) {
      // Mock mode: simulate biometric authentication
      await Future.delayed(const Duration(milliseconds: 500));
      _resetFailedAttempts();
      return true;
    }

    if (!isBiometricAvailable.value) {
      error.value = 'Biometric authentication is not available';
      return false;
    }

    try {
      isLoading.value = true;
      error.value = '';

      final bool authenticated = await _localAuth.authenticate(
        localizedReason: 'Authenticate to access SashLive',
      );

      if (authenticated) {
        _resetFailedAttempts();
        return true;
      } else {
        error.value = 'Authentication failed';
        _handleFailedAttempt();
        return false;
      }
    } catch (e) {
      error.value = 'Biometric authentication error: ${e.toString()}';
      _handleFailedAttempt();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Login with biometric authentication
  /// This method attempts biometric authentication and if successful,
  /// retrieves stored credentials to complete the login
  Future<void> loginWithBiometric() async {
    if (!isBiometricEnabled.value) {
      error.value = 'Biometric authentication is not enabled';
      return;
    }

    if (isLockedOut.value) {
      error.value =
          'Too many failed attempts. Please wait ${lockoutSecondsRemaining.value}s';
      return;
    }

    try {
      isLoading.value = true;
      error.value = '';

      // Authenticate with biometric
      final bool authenticated = await authenticateWithBiometric();

      if (authenticated) {
        if (_isMock) {
          // Mock mode: biometric success → go straight to main
          Get.offAllNamed(AppRoutes.main);
          return;
        }

        // In a production app, you would retrieve stored credentials here
        // and complete the login flow. For now, we'll just mark as successful.
        // The actual credential storage and retrieval should be implemented
        // based on your security requirements.

        // Example: Retrieve stored email/token
        final String? storedEmail =
            await _secureStorage.read(key: 'user_email');
        final String? storedToken =
            await _secureStorage.read(key: 'session_token');

        if (storedEmail != null && storedToken != null) {
          // Load user data using stored credentials
          // This is a simplified example - implement proper token validation
          final uid = (await ParseUser.currentUser())?.objectId;
          if (uid != null) {
            await _loadUserData(uid);
          } else {
            error.value =
                'Session expired. Please login with email/password first.';
          }
        } else {
          error.value =
              'No stored credentials found. Please login with email/password first.';
        }
      }
    } catch (e) {
      error.value = 'Biometric login failed: ${e.toString()}';
      _handleFailedAttempt();
    } finally {
      isLoading.value = false;
    }
  }

  /// Get available biometric types on the device
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }
}
