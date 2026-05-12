import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/services/agora_token_service.dart';
import 'package:sashlive/core/services/analytics_service.dart';
import 'package:sashlive/core/services/app_service.dart';
import 'package:sashlive/core/services/beauty_filter_service.dart';
import 'package:sashlive/core/services/commission_service.dart';
import 'package:sashlive/core/services/connectivity_service.dart';
import 'package:sashlive/core/services/content_filter_service.dart';
import 'package:sashlive/core/services/deep_link_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import 'package:sashlive/core/services/gdpr_service.dart';
import 'package:sashlive/core/services/game_multiplayer_service.dart';
import 'package:sashlive/core/services/gift_catalog_service.dart';
import 'package:sashlive/core/services/moderation_service.dart';
import 'package:sashlive/core/services/offline_queue_service.dart';
import 'package:sashlive/core/services/social_service.dart';
import 'package:sashlive/core/services/gift_animation_service.dart';
import 'package:sashlive/core/services/monitoring_service.dart';
import 'package:sashlive/core/services/notification_service.dart';
import 'package:sashlive/core/services/progression_service.dart';
import 'package:sashlive/core/services/revenue_cat_service.dart';
import 'package:sashlive/core/services/video_processing_service.dart';
import 'package:sashlive/core/services/webrtc_service.dart';
import 'package:sashlive/core/services/withdrawal_gateway_service.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';
import 'package:sashlive/features/notifications/controllers/notification_controller.dart';
import 'package:sashlive/features/wallet/controllers/wallet_controller.dart';

/// InitialBinding — registered once at app startup.
///
/// Registration order matters: services listed earlier can be safely
/// referenced by services listed later.  All services here are permanent
/// (never disposed for the lifetime of the app).
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // 1. AppService — pre-registered in main() before runApp() to avoid a
    //    race condition with SashLiveApp.build(). The Get.putOrFind pattern
    //    below is a safe no-op if the instance already exists.
    if (!Get.isRegistered<AppService>()) {
      Get.put(AppService(), permanent: true);
    }

    // 2. Mock service — must be registered before AuthController in mock mode
    //    so that MockService.enabled is honoured during auth initialisation.
    if (MockService.enabled) {
      Get.put(MockService(), permanent: true);
    }

    // 3. Auth controller — core dependency used everywhere.
    Get.put(AuthController(), permanent: true);

    // 4. Connectivity — monitors network state and manages offline queue.
    Get.put(ConnectivityService(), permanent: true);

    // 4a. Parse Repository — centralized Parse data layer with
    //     retry logic, in-memory caching, and batch write support.
    if (!MockService.enabled) {
      Get.put(ParseRepository(), permanent: true);
    }

    // 4b. Offline Queue — persists failed Parse writes to Hive and
    //     replays them when connectivity is restored.
    Get.put(OfflineQueueService(), permanent: true);

    // 5. Analytics — Sentry + Custom Analytics.
    //    Registered early so other services can log events during init.
    Get.put(AnalyticsService(), permanent: true);

    // 6. Monitoring — Sentry + Mixpanel performance tracing.
    final monitoring = MonitoringService();
    Get.put(monitoring, permanent: true);
    // Initialize asynchronously — non-blocking so startup isn't delayed.
    monitoring.initialize();

    // 7. Agora token service — live streaming token generation.
    //    Skipped in mock mode (no real Agora credentials available).
    if (!MockService.enabled) {
      Get.put(AgoraTokenService(), permanent: true);
    }

    // 8. Notification service — FCM + local notifications.
    //    Pre-registered and initialized in main() before runApp(); only put if
    //    not already present to avoid replacing the initialized instance.
    if (!Get.isRegistered<NotificationService>()) {
      Get.put(NotificationService(), permanent: true);
    }

    // 9. Deep link service — handles sashlive:// and https:// links.
    //    Same pattern — pre-registered in main().
    if (!Get.isRegistered<DeepLinkService>()) {
      Get.put(DeepLinkService(), permanent: true);
    }

    // 10. WebRTC service — fallback for Agora in restricted regions.
    Get.put(WebRTCService(), permanent: true);

    // 11. Video processing service — VLOG compression, trimming, thumbnails.
    Get.put(VideoProcessingService(), permanent: true);

    // 12. RevenueCat service — IAP, subscriptions, VIP tiers.
    Get.put(RevenueCatService(), permanent: true);

    // 13. Progression service — XP, levels, badges.
    Get.put(ProgressionService(), permanent: true);

    // 14. Commission service — gift revenue split calculations.
    Get.put(CommissionService(), permanent: true);

    // 15. Beauty filter service — Agora beauty/colour filters for live streams.
    Get.put(BeautyFilterService(), permanent: true);

    // 16. Gift animation service — queues and plays gift animations.
    Get.put(GiftAnimationService(), permanent: true);

    // 17. Content filter service — AI text/image moderation.
    Get.put(ContentFilterService(), permanent: true);

    // 18. Game multiplayer service — Parse-backed real-time game rooms.
    if (!MockService.enabled) {
      Get.put(GameMultiplayerService(), permanent: true);
    }

    // 19. Withdrawal gateway service — multi-gateway payout processing.
    Get.put(WithdrawalGatewayService(), permanent: true);

    // 20. GDPR service — data export, account deletion, consent management.
    Get.put(GdprService(), permanent: true);

    // 21. Moderation service — report management, ban/suspend/warn actions.
    Get.put(ModerationService(), permanent: true);

    // 22. Social service — follow/unfollow/block/mute/share/referral.
    Get.put(SocialService(), permanent: true);

    // 23. Gift catalog service — loads gift catalog from Parse (or mock).
    //     Registered early so live/shop screens can access it immediately.
    Get.put(GiftCatalogService(), permanent: true);

    // 24. Notification controller — depends on AuthController (step 3).
    Get.put(NotificationController(), permanent: true);

    // 25. Wallet controller — lazy-loaded with fenix so it is recreated if
    //     disposed and re-requested (e.g. after logout / re-login).
    Get.lazyPut(() => WalletController(), fenix: true);
  }
}
