import 'package:flutter/foundation.dart';

/// Agora RTC Configuration for SashLive
class AgoraConfig {
  /// Agora App ID — injected at build time via --dart-define=AGORA_APP_ID=...
  static const String appId =
      String.fromEnvironment('AGORA_APP_ID', defaultValue: '');

  /// Asserts that the Agora App ID has been configured at build time.
  static void assertConfigured() {
    assert(appId.isNotEmpty || kDebugMode,
        'AGORA_APP_ID must be set via --dart-define',);
  }

  /// Default channel name for testing
  static const String testChannel = 'sashlive_test';

  /// Primary Certificate — MUST only be used server-side for token generation.
  /// NEVER include this value in client-side code or ship it in the app binary.
  /// Keep it secret and store it in secure server environment variables only.
  // static const String primaryCertificate = '307e8b6dcfae409d85e8099c0c07366a';

  /// Token expiry in seconds (24 hours)
  static const int tokenExpirySeconds = 86400;

  /// Generate a channel name for a live stream
  static String channelForLive(String liveId) => 'live_$liveId';

  /// Generate a channel name for a PK battle
  static String channelForPk(String liveId1, String liveId2) {
    final ids = [liveId1, liveId2]..sort();
    return 'pk_${ids[0]}_${ids[1]}';
  }

  /// Generate a channel name for an audio room
  static String channelForAudioRoom(String roomId) => 'audio_$roomId';

  /// Generate a channel name for a video room
  static String channelForVideoRoom(String roomId) => 'video_$roomId';
}
