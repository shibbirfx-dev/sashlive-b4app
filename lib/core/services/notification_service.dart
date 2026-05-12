import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:sashlive/features/auth/controllers/auth_controller.dart';

import '../mock/mock_service.dart';
import '../routes/app_routes.dart';

/// Notification Service
/// Mock mode: no-op stubs
/// Production mode: flutter_local_notifications only (push via Parse later)
class NotificationService extends GetxService {
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'sashlive_high_importance',
    'SashLive Notifications',
    description: 'Live streams, gifts, messages, and social notifications',
    importance: Importance.high,
  );

  Future<void> initialize() async {
    if (MockService.enabled) {
      Get.log('[NotificationService] Initialized (mock mode)');
      return;
    }

    // Local Notifications (Android channel + iOS settings)
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create high-importance channel for Android 8+
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    Get.log('[NotificationService] Initialized (production mode)');
  }

  Future<String?> getToken() async {
    if (MockService.enabled) {
      return 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
    }
    // No push token for now
    return null;
  }

  Future<void> subscribeToTopic(String topic) async {
    Get.log('[NotificationService] Subscribed to topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    Get.log('[NotificationService] Unsubscribed from topic: $topic');
  }

  void _onNotificationTap(NotificationResponse response) {
    Get.log('[NotificationService] Notification tapped: ${response.payload}');
  }

  void handleNotificationNavigation(Map<String, dynamic> data) {
    // Check authentication before navigating
    try {
      if (!Get.isRegistered<AuthController>()) {
        Get.log('[NotificationService] AuthController not ready, delaying navigation');
        Future.delayed(const Duration(seconds: 1), () => handleNotificationNavigation(data));
        return;
      }
      final authCtrl = Get.find<AuthController>();
      if (authCtrl.currentUser.value == null) {
        Get.log('[NotificationService] User not logged in, skipping navigation');
        return;
      }
    } catch (e) {
      Get.log('[NotificationService] Error during navigation check: $e');
      return;
    }

    final type = data['type'];
    switch (type) {
      case 'live':
        Get.toNamed(AppRoutes.watchLive, arguments: data);
        break;
      case 'chat':
        Get.toNamed(AppRoutes.chat, arguments: data);
        break;
      case 'follow':
        Get.toNamed(AppRoutes.userProfile, arguments: data);
        break;
      default:
        Get.toNamed(AppRoutes.notifications);
    }
  }

}
