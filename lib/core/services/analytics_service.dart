import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../mock/mock_service.dart';

/// Analytics service for tracking user behavior and app performance
///
/// Integrates with:
/// - Sentry for error tracking
/// - Custom event tracking
class AnalyticsService extends GetxService {
  // Event counters
  final RxMap<String, int> eventCounts = <String, int>{}.obs;


  // ═══════════════════════════════════════════════════════════════════════════
  // User Properties
  // ═══════════════════════════════════════════════════════════════════════════

  /// Set user ID
  Future<void> setUserId(String userId) async {
    if (MockService.enabled) return;

    try {
      Sentry.configureScope((scope) {
        scope.setUser(SentryUser(id: userId));
      });
      debugPrint('[Analytics] User ID set: $userId');
    } catch (e) {
      debugPrint('[Analytics] Error setting user ID: $e');
    }
  }

  /// Set user properties
  Future<void> setUserProperties({
    String? userType,
    String? vipLevel,
    int? level,
    bool? isHost,
  }) async {
    if (MockService.enabled) return;

    try {
      Sentry.configureScope((scope) {
        if (userType != null) scope.setTag('user_type', userType);
        if (vipLevel != null) scope.setTag('vip_level', vipLevel);
        if (level != null) scope.setTag('level', level.toString());
        if (isHost != null) scope.setTag('is_host', isHost.toString());
      });
      debugPrint('[Analytics] User properties set');
    } catch (e) {
      debugPrint('[Analytics] Error setting user properties: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Screen Tracking
  // ═══════════════════════════════════════════════════════════════════════════

  /// Log screen view
  Future<void> logScreenView(String screenName, {String? screenClass}) async {
    if (MockService.enabled) {
      _incrementEventCount('screen_view');
      return;
    }

    debugPrint('[Analytics] Screen view: $screenName');
    Sentry.addBreadcrumb(Breadcrumb(
      message: 'Screen View: $screenName',
      category: 'navigation',
    ));
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Authentication Events
  // ═══════════════════════════════════════════════════════════════════════════

  /// Log sign up
  Future<void> logSignUp(String method) async {
    await _logEvent('sign_up', parameters: {'method': method});
  }

  /// Log login
  Future<void> logLogin(String method) async {
    await _logEvent('login', parameters: {'method': method});
  }

  /// Log logout
  Future<void> logLogout() async {
    await _logEvent('logout');
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Live Streaming Events
  // ═══════════════════════════════════════════════════════════════════════════

  /// Log live stream start
  Future<void> logLiveStreamStart({
    required String liveId,
    required String title,
    required String type,
  }) async {
    await _logEvent('live_stream_start', parameters: {
      'live_id': liveId,
      'title': title,
      'type': type,
    });
  }

  /// Log live stream end
  Future<void> logLiveStreamEnd({
    required String liveId,
    required int duration,
    required int viewerCount,
    required int totalGifts,
  }) async {
    await _logEvent('live_stream_end', parameters: {
      'live_id': liveId,
      'duration': duration,
      'viewer_count': viewerCount,
      'total_gifts': totalGifts,
    });
  }

  /// Log live stream join
  Future<void> logLiveStreamJoin(String liveId) async {
    await _logEvent('live_stream_join', parameters: {'live_id': liveId});
  }

  /// Log live stream leave
  Future<void> logLiveStreamLeave({
    required String liveId,
    required int watchTime,
  }) async {
    await _logEvent('live_stream_leave', parameters: {
      'live_id': liveId,
      'watch_time': watchTime,
    });
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Monetization Events
  // ═══════════════════════════════════════════════════════════════════════════

  /// Log purchase
  Future<void> logPurchase({
    required String transactionId,
    required double value,
    required String currency,
    required String itemId,
    required String itemName,
  }) async {
    await _logEvent('purchase', parameters: {
      'transaction_id': transactionId,
      'value': value,
      'currency': currency,
      'item_id': itemId,
      'item_name': itemName,
    });
  }

  /// Log gift sent
  Future<void> logGiftSent({
    required String giftId,
    required String giftName,
    required int coins,
    required String receiverId,
    String? liveId,
  }) async {
    await _logEvent('gift_sent', parameters: {
      'gift_id': giftId,
      'gift_name': giftName,
      'coins': coins,
      'receiver_id': receiverId,
      if (liveId != null) 'live_id': liveId,
    });
  }

  /// Log gift received
  Future<void> logGiftReceived({
    required String giftId,
    required String giftName,
    required int diamonds,
    required String senderId,
  }) async {
    await _logEvent('gift_received', parameters: {
      'gift_id': giftId,
      'gift_name': giftName,
      'diamonds': diamonds,
      'sender_id': senderId,
    });
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Social Events
  // ═══════════════════════════════════════════════════════════════════════════

  /// Log post created
  Future<void> logPostCreated(String postType) async {
    await _logEvent('post_created', parameters: {'post_type': postType});
  }

  /// Log post liked
  Future<void> logPostLiked(String postId) async {
    await _logEvent('post_liked', parameters: {'post_id': postId});
  }

  /// Log post shared
  Future<void> logPostShared(String postId, String method) async {
    await _logEvent('share', parameters: {
      'content_type': 'post',
      'item_id': postId,
      'method': method,
    });
  }

  /// Log follow
  Future<void> logFollow(String userId) async {
    await _logEvent('follow', parameters: {'user_id': userId});
  }

  /// Log unfollow
  Future<void> logUnfollow(String userId) async {
    await _logEvent('unfollow', parameters: {'user_id': userId});
  }

  /// Log message sent
  Future<void> logMessageSent(String chatType) async {
    await _logEvent('message_sent', parameters: {'chat_type': chatType});
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Game Events
  // ═══════════════════════════════════════════════════════════════════════════

  /// Log game start
  Future<void> logGameStart(String gameType) async {
    await _logEvent('game_start', parameters: {'game_type': gameType});
  }

  /// Log game end
  Future<void> logGameEnd({
    required String gameType,
    required int score,
    required int duration,
    required int coinsWon,
  }) async {
    await _logEvent('game_end', parameters: {
      'game_type': gameType,
      'score': score,
      'duration': duration,
      'coins_won': coinsWon,
    });
  }

  /// Log level up
  Future<void> logLevelUp(int level) async {
    await _logEvent('level_up', parameters: {'level': level});
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Error Tracking
  // ═══════════════════════════════════════════════════════════════════════════

  /// Log error
  Future<void> logError({
    required String error,
    StackTrace? stackTrace,
    String? reason,
    bool fatal = false,
  }) async {
    if (MockService.enabled) {
      debugPrint('[Analytics] Error: $error');
      return;
    }

    try {
      await Sentry.captureException(
        Exception(error),
        stackTrace: stackTrace,
        withScope: (scope) {
          if (reason != null) scope.setContexts('reason', reason);
          if (fatal) scope.setTag('fatal', 'true');
        },
      );
      debugPrint('[Analytics] Error logged: $error');
    } catch (e) {
      debugPrint('[Analytics] Error logging error: $e');
    }
  }

  /// Log custom error
  Future<void> logCustomError(String message,
      {Map<String, dynamic>? data}) async {
    await _logEvent('error', parameters: {
      'message': message,
      if (data != null) ...data,
    });
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Performance Tracking
  // ═══════════════════════════════════════════════════════════════════════════

  /// Start performance trace
  Future<void> startTrace(String name) async {
    debugPrint('[Analytics] Trace started: $name');
  }

  /// Stop performance trace
  Future<void> stopTrace(String name) async {
    debugPrint('[Analytics] Trace stopped: $name');
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Custom Events
  // ═══════════════════════════════════════════════════════════════════════════

  /// Log custom event
  Future<void> logCustomEvent(String name,
      {Map<String, dynamic>? parameters}) async {
    await _logEvent(name, parameters: parameters);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Private Methods
  // ═══════════════════════════════════════════════════════════════════════════

  /// Internal event logging
  Future<void> _logEvent(String name,
      {Map<String, dynamic>? parameters}) async {
    _incrementEventCount(name);
    debugPrint('[Analytics] Event logged: $name ${parameters ?? ''}');
    
    if (!MockService.enabled) {
      Sentry.addBreadcrumb(Breadcrumb(
        message: 'Event: $name',
        data: parameters,
        category: 'analytics',
      ));
    }
  }

  /// Increment event count (for mock mode)
  void _incrementEventCount(String event) {
    eventCounts[event] = (eventCounts[event] ?? 0) + 1;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // Reporting
  // ═══════════════════════════════════════════════════════════════════════════

  /// Get event summary (mock mode only)
  Map<String, int> getEventSummary() {
    return Map.from(eventCounts);
  }

  /// Clear event counts (mock mode only)
  void clearEventCounts() {
    eventCounts.clear();
  }
}
