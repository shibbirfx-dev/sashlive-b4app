import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';

class FaceAuthScreen extends StatefulWidget {
  const FaceAuthScreen({super.key});

  @override
  State<FaceAuthScreen> createState() => _FaceAuthScreenState();
}

class _FaceAuthScreenState extends State<FaceAuthScreen>
    with WidgetsBindingObserver {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  final RxBool isBiometricEnabled = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool canCheckBiometrics = false.obs;
  final RxList<BiometricType> availableBiometrics = <BiometricType>[].obs;
  final RxString errorMessage = ''.obs;
  final RxBool isAuthenticating = false.obs;

  // PIN fallback
  final _pinController = TextEditingController();
  final RxBool showPinFallback = false.obs;
  final RxBool isPinVisible = false.obs;
  final RxInt pinAttempts = 0.obs;
  static const int _maxPinAttempts = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkBiometricSupport();
    _loadBiometricPreference();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pinController.dispose();
    // Cancel any in-progress biometric auth when leaving
    _localAuth.stopAuthentication();
    super.dispose();
  }

  /// Re-check biometric support when app resumes (user may have enrolled
  /// biometrics in Settings while the app was backgrounded).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkBiometricSupport();
    }
  }

  Future<void> _checkBiometricSupport() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final bool canCheck = await _localAuth.canCheckBiometrics;
      final bool isDeviceSupported = await _localAuth.isDeviceSupported();

      canCheckBiometrics.value = canCheck || isDeviceSupported;

      if (canCheckBiometrics.value) {
        final List<BiometricType> biometrics =
            await _localAuth.getAvailableBiometrics();
        availableBiometrics.value = biometrics;

        if (biometrics.isEmpty) {
          errorMessage.value =
              'No biometric methods enrolled. Please set up Face ID or fingerprint in your device Settings.';
        }
      } else {
        errorMessage.value =
            'Biometric authentication is not available on this device.';
      }
    } catch (e) {
      errorMessage.value = 'Error checking biometric support: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadBiometricPreference() async {
    try {
      final String? enabled =
          await _secureStorage.read(key: 'biometric_enabled');
      isBiometricEnabled.value = enabled == 'true';
    } catch (e) {
      debugPrint('Error loading biometric preference: $e');
    }
  }

  Future<void> _saveBiometricPreference(bool enabled) async {
    try {
      await _secureStorage.write(
        key: 'biometric_enabled',
        value: enabled.toString(),
      );
      isBiometricEnabled.value = enabled;
    } catch (e) {
      errorMessage.value = 'Error saving preference: ${e.toString()}';
    }
  }

  Future<void> _toggleBiometric(bool value) async {
    if (!canCheckBiometrics.value || availableBiometrics.isEmpty) {
      Get.snackbar(
        'Not Available',
        'Biometric authentication is not available on this device.',
        backgroundColor: AppColors.error.withValues(alpha: 0.9),
        colorText: AppColors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (value) {
      // Require a successful biometric scan before enabling
      final bool authenticated = await _authenticateWithBiometric();
      if (authenticated) {
        await _saveBiometricPreference(true);
        Get.snackbar(
          '✅ Enabled',
          '${_getBiometricTypeLabel()} login is now active.',
          backgroundColor: AppColors.success.withValues(alpha: 0.9),
          colorText: AppColors.white,
          snackPosition: SnackPosition.TOP,
        );
      }
      // If auth failed, the toggle stays off — no extra action needed.
    } else {
      await _saveBiometricPreference(false);
      showPinFallback.value = false;
      errorMessage.value = '';
      Get.snackbar(
        'Disabled',
        'Biometric authentication has been turned off.',
        backgroundColor: AppColors.info.withValues(alpha: 0.9),
        colorText: AppColors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  Future<bool> _authenticateWithBiometric() async {
    if (isAuthenticating.value) return false; // prevent double-tap

    try {
      isAuthenticating.value = true;
      errorMessage.value = '';
      showPinFallback.value = false;

      final bool authenticated = await _localAuth.authenticate(
        localizedReason: 'Authenticate to access SashLive',
      );

      if (authenticated) {
        final auth = Get.find<AuthController>();
        // Sync the enabled state with AuthController so the rest of the app
        // knows biometric is active.
        if (!isBiometricEnabled.value) {
          // triggered via "Test Authentication" before toggle is on — just
          // show success without persisting the preference.
        } else {
          await auth.setBiometricEnabled(true);
        }
        Get.snackbar(
          '✅ Authenticated',
          '${_getBiometricTypeLabel()} verified successfully.',
          backgroundColor: AppColors.success.withValues(alpha: 0.9),
          colorText: AppColors.white,
          snackPosition: SnackPosition.TOP,
        );
        return true;
      } else {
        errorMessage.value = 'Authentication was not completed.';
        return false;
      }
    } on PlatformException catch (e) {
      // Handle specific platform errors with user-friendly messages
      final String msg = _platformErrorMessage(e.code);
      errorMessage.value = msg;
      // Only show PIN fallback for lockout / too-many-attempts errors
      if (e.code == 'LockedOut' ||
          e.code == 'PermanentlyLockedOut' ||
          e.code == 'NotEnrolled') {
        showPinFallback.value = true;
      }
      return false;
    } catch (e) {
      errorMessage.value = 'Authentication error: ${e.toString()}';
      showPinFallback.value = true;
      return false;
    } finally {
      isAuthenticating.value = false;
    }
  }

  String _platformErrorMessage(String code) {
    switch (code) {
      case 'NotAvailable':
        return 'Biometric hardware is not available on this device.';
      case 'NotEnrolled':
        return 'No biometrics enrolled. Please set up Face ID or fingerprint in Settings.';
      case 'LockedOut':
        return 'Too many failed attempts. Biometrics temporarily locked. Use your PIN.';
      case 'PermanentlyLockedOut':
        return 'Biometrics permanently locked. Please use your PIN or restart your device.';
      case 'PasscodeNotSet':
        return 'Device passcode is not set. Please set a passcode in Settings first.';
      default:
        return 'Biometric authentication failed. Please try again.';
    }
  }

  Future<void> _authenticateWithPin() async {
    final pin = _pinController.text.trim();

    if (pin.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your PIN.',
        backgroundColor: AppColors.error.withValues(alpha: 0.9),
        colorText: AppColors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (pin.length < 4) {
      Get.snackbar(
        'Error',
        'PIN must be at least 4 digits.',
        backgroundColor: AppColors.error.withValues(alpha: 0.9),
        colorText: AppColors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (pinAttempts.value >= _maxPinAttempts) {
      errorMessage.value =
          'Too many incorrect PIN attempts. Please contact support.';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final String? storedPin = await _secureStorage.read(key: 'user_pin');

      if (storedPin == null) {
        // No PIN set — guide user to set one up
        errorMessage.value = '';
        showPinFallback.value = false;
        _showNoPinDialog();
        return;
      }

      if (pin == storedPin) {
        pinAttempts.value = 0;
        _pinController.clear();
        showPinFallback.value = false;
        errorMessage.value = '';
        Get.snackbar(
          '✅ PIN Verified',
          'Authentication successful.',
          backgroundColor: AppColors.success.withValues(alpha: 0.9),
          colorText: AppColors.white,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        pinAttempts.value++;
        final remaining = _maxPinAttempts - pinAttempts.value;
        errorMessage.value = remaining > 0
            ? 'Incorrect PIN. $remaining attempt${remaining == 1 ? '' : 's'} remaining.'
            : 'Too many incorrect PIN attempts. Please contact support.';
        _pinController.clear();
      }
    } catch (e) {
      errorMessage.value = 'PIN verification error: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  void _showNoPinDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'No PIN Set',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'You haven\'t set up a PIN yet. Set one up in Wallet Security to use it as a biometric fallback.',
          style: TextStyle(color: AppColors.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Later', style: TextStyle(color: AppColors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.toNamed(AppRoutes.walletSecurity);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Set Up PIN'),
          ),
        ],
      ),
    );
  }

  String _getBiometricTypeLabel() {
    if (availableBiometrics.contains(BiometricType.face)) {
      return 'Face Recognition';
    } else if (availableBiometrics.contains(BiometricType.fingerprint)) {
      return 'Fingerprint';
    } else if (availableBiometrics.contains(BiometricType.iris)) {
      return 'Iris Scan';
    } else if (availableBiometrics.contains(BiometricType.strong) ||
        availableBiometrics.contains(BiometricType.weak)) {
      return 'Biometric';
    }
    return 'Biometric Authentication';
  }

  IconData _getBiometricIcon() {
    if (availableBiometrics.contains(BiometricType.face)) {
      return Icons.face_rounded;
    } else if (availableBiometrics.contains(BiometricType.fingerprint)) {
      return Icons.fingerprint_rounded;
    } else if (availableBiometrics.contains(BiometricType.iris)) {
      return Icons.remove_red_eye_rounded;
    }
    return Icons.security_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
          tooltip: 'Back',
        ),
        title: const Text(
          'Biometric Authentication',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Obx(() {
        // Show full-screen loader only during initial capability check
        if (isLoading.value &&
            !isAuthenticating.value &&
            availableBiometrics.isEmpty &&
            errorMessage.value.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Biometric icon ──────────────────────────────────────────
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: canCheckBiometrics.value &&
                            availableBiometrics.isNotEmpty
                        ? AppColors.primaryGradient
                        : const LinearGradient(
                            colors: [AppColors.grey, AppColors.textSecondary],
                          ),
                    boxShadow: [
                      BoxShadow(
                        color: (canCheckBiometrics.value &&
                                    availableBiometrics.isNotEmpty
                                ? AppColors.primary
                                : AppColors.grey)
                            .withValues(alpha: 0.3),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    _getBiometricIcon(),
                    color: AppColors.white,
                    size: 60,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // ── Title & description ─────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Text(
                      _getBiometricTypeLabel(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      canCheckBiometrics.value && availableBiometrics.isNotEmpty
                          ? 'Secure and convenient authentication'
                          : 'Not available on this device',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // ── Enable / Disable toggle card ────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getBiometricIcon(),
                        color: isBiometricEnabled.value
                            ? AppColors.primary
                            : AppColors.grey,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Enable Biometric Login',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isBiometricEnabled.value
                                ? 'Biometric authentication is enabled'
                                : 'Use biometric to sign in quickly',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: isBiometricEnabled.value,
                      onChanged: canCheckBiometrics.value &&
                              availableBiometrics.isNotEmpty
                          ? _toggleBiometric
                          : null,
                      // FIX: added activeTrackColor so the track matches the
                      // brand colour when enabled (was missing before).
                      activeThumbColor: AppColors.primary,
                      activeTrackColor:
                          AppColors.primary.withValues(alpha: 0.4),
                      inactiveThumbColor: AppColors.grey,
                      inactiveTrackColor: AppColors.card,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Error / status message ──────────────────────────────────
              if (errorMessage.value.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          errorMessage.value,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                      // Dismiss button
                      GestureDetector(
                        onTap: () => errorMessage.value = '',
                        child: const Icon(Icons.close_rounded,
                            color: AppColors.error, size: 18),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // ── Test authentication button ──────────────────────────────
              if (canCheckBiometrics.value && availableBiometrics.isNotEmpty)
                GradientButton(
                  text: isAuthenticating.value
                      ? 'Authenticating…'
                      : 'Test ${_getBiometricTypeLabel()}',
                  isLoading: isAuthenticating.value,
                  onPressed: isAuthenticating.value
                      ? null
                      : () async {
                          await _authenticateWithBiometric();
                        },
                ),

              const SizedBox(height: 16),

              // ── PIN fallback section ────────────────────────────────────
              if (showPinFallback.value) ...[
                const Divider(color: AppColors.border, height: 40),
                Row(
                  children: [
                    const Icon(Icons.lock_outline_rounded,
                        color: AppColors.warning, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'PIN Fallback',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                    const Spacer(),
                    // Allow user to dismiss the PIN section
                    GestureDetector(
                      onTap: () {
                        showPinFallback.value = false;
                        _pinController.clear();
                        errorMessage.value = '';
                        pinAttempts.value = 0;
                      },
                      child: const Icon(Icons.close_rounded,
                          color: AppColors.grey, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Biometric authentication failed. Enter your PIN to continue.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Obx(() => TextField(
                      controller: _pinController,
                      obscureText: !isPinVisible.value,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      // Only allow digits
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        letterSpacing: 8,
                      ),
                      onSubmitted: (_) => _authenticateWithPin(),
                      decoration: InputDecoration(
                        hintText: 'Enter PIN',
                        hintStyle: const TextStyle(
                          color: AppColors.hintText,
                          letterSpacing: 0,
                        ),
                        filled: true,
                        fillColor: AppColors.inputFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                        prefixIcon: const Icon(
                          Icons.lock_outline_rounded,
                          color: AppColors.grey,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            isPinVisible.value
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.grey,
                          ),
                          onPressed: () =>
                              isPinVisible.value = !isPinVisible.value,
                          tooltip: isPinVisible.value ? 'Hide PIN' : 'Show PIN',
                        ),
                        counterText: '',
                      ),
                    )),
                const SizedBox(height: 16),
                GradientButton(
                  text: 'Verify PIN',
                  isLoading: isLoading.value,
                  onPressed: pinAttempts.value >= _maxPinAttempts
                      ? null
                      : _authenticateWithPin,
                ),
              ],

              const SizedBox(height: 32),

              // ── Info card ───────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.info.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.info,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'About Biometric Authentication',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildInfoItem(
                      Icons.shield_outlined,
                      'Your biometric data never leaves your device.',
                    ),
                    _buildInfoItem(
                      Icons.memory_rounded,
                      'Authentication is handled by your device\'s secure hardware.',
                    ),
                    _buildInfoItem(
                      Icons.pin_outlined,
                      'You can always use your PIN as a fallback.',
                    ),
                    _buildInfoItem(
                      Icons.toggle_off_outlined,
                      'Disable anytime from this screen.',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Go to device settings shortcut ──────────────────────────
              if (!canCheckBiometrics.value || availableBiometrics.isEmpty) ...[
                GestureDetector(
                  onTap: () {
                    Get.snackbar(
                      'Open Settings',
                      'Go to your device Settings → Face ID / Touch ID to enroll biometrics.',
                      backgroundColor: AppColors.surface,
                      colorText: AppColors.white,
                      snackPosition: SnackPosition.BOTTOM,
                      duration: const Duration(seconds: 4),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.settings_rounded,
                            color: AppColors.primary, size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Set up biometrics in device Settings',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            color: AppColors.grey, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.info, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
