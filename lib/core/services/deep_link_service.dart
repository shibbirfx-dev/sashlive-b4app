import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';
import '../routes/app_routes.dart';

/// Deep Link Service - Handles sashlive:// URI scheme and HTTPS web links
/// Uses the `app_links` package for both cold-start and warm-start deep links.
class DeepLinkService extends GetxService {
  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _sub;

  /// Initialize deep link handling.
  /// Call once from [InitialBinding] or [AppService.onInit].
  Future<void> initialize() async {
    try {
      // Handle cold-start deep link (app launched via link)
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        Get.log('[DeepLinkService] Cold-start link: $initialUri');
        // Delay to ensure navigator is ready
        await Future.delayed(const Duration(milliseconds: 500));
        handleLink(initialUri);
      }

      // Handle warm-start deep links (app already running)
      _sub = _appLinks.uriLinkStream.listen(
        (uri) {
          Get.log('[DeepLinkService] Warm-start link: $uri');
          handleLink(uri);
        },
        onError: (Object e) {
          debugPrint('[DeepLinkService] Stream error: $e');
          // Silently ignore — unknown URI schemes or malformed links
        },
      );

      Get.log('[DeepLinkService] Initialized');
    } catch (e) {
      debugPrint('[DeepLinkService] Init error: $e');
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    _sub = null;
    super.onClose();
  }

  /// Handle incoming deep link URI and navigate to the correct route.
  void handleLink(Uri uri) {
    Get.log('[DeepLinkService] Handling link: $uri');

    // Check authentication before navigating
    try {
      final authCtrl = Get.find<AuthController>();
      if (authCtrl.currentUser.value == null) {
        Get.log('[DeepLinkService] User not logged in, skipping navigation');
        return;
      }
    } catch (_) {
      Get.log('[DeepLinkService] AuthController not ready');
      return;
    }

    final path = uri.path;
    final params = uri.queryParameters;

    // Validate extracted IDs — only allow alphanumeric, hyphens, underscores
    String? safeId(String? raw) {
      if (raw == null || raw.isEmpty) return null;
      final clean = raw.trim();
      if (!RegExp(r'^[a-zA-Z0-9_\-]{1,128}$').hasMatch(clean)) return null;
      return clean;
    }

    // sashlive://live/{id} or /live/{id}
    if (path.contains('/live/')) {
      final liveId = safeId(params['id'] ?? path.split('/live/').last);
      if (liveId == null) return;
      Get.toNamed(AppRoutes.watchLive, arguments: {'liveId': liveId});
    }
    // sashlive://profile/{id} or /profile/{id} or /user/{id}
    else if (path.contains('/profile/') || path.contains('/user/')) {
      final raw = params['id'] ??
          (path.contains('/profile/')
              ? path.split('/profile/').last
              : path.split('/user/').last);
      final userId = safeId(raw);
      if (userId == null) return;
      Get.toNamed(AppRoutes.userProfile, arguments: {'userId': userId});
    }
    // sashlive://gift/{id} or /gift/{id}
    else if (path.contains('/gift/')) {
      final giftId = safeId(params['id'] ?? path.split('/gift/').last);
      if (giftId == null) return;
      Get.toNamed(AppRoutes.giftCatalog, arguments: {'giftId': giftId});
    }
    // sashlive://invite/{code} or /invite?code={code}
    else if (path.contains('/invite')) {
      final raw = params['code'] ?? path.split('/invite/').last;
      final code = safeId(raw);
      if (code == null) return;
      Get.toNamed(AppRoutes.register, arguments: {'inviteCode': code});
    }
    // sashlive://post/{id} or /post/{id}
    else if (path.contains('/post/')) {
      final postId = safeId(params['id'] ?? path.split('/post/').last);
      if (postId == null) return;
      Get.toNamed(AppRoutes.postDetail, arguments: {'postId': postId});
    }
    // sashlive://family/{id} or /family/{id}
    else if (path.contains('/family/')) {
      final familyId = safeId(params['id'] ?? path.split('/family/').last);
      if (familyId == null) return;
      Get.toNamed(AppRoutes.family, arguments: {'familyId': familyId});
    } else {
      Get.log('[DeepLinkService] Unknown path: $path');
    }
  }

  /// Generate deep link for user profile
  static String generateUserLink(String userId) => 'sashlive://profile/$userId';

  /// Generate deep link for invite
  static String generateInviteLink(String code) => 'sashlive://invite/$code';

  /// Generate deep link for live stream
  static String generateLiveLink(String liveId) => 'sashlive://live/$liveId';

  /// Generate deep link for gift
  static String generateGiftLink(String giftId) => 'sashlive://gift/$giftId';

  /// Generate deep link for post
  static String generatePostLink(String postId) => 'sashlive://post/$postId';

  /// Generate web link (for sharing outside app)
  static String generateWebLink(String path) => 'https://sashlive.app/$path';
}
