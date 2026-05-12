import 'package:dio/dio.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response;

/// Service for generating and managing Agora RTC tokens
///
/// This service communicates with the backend token server to generate
/// secure Agora tokens for live streaming. Tokens are required for:
/// - Starting a live stream (publisher role)
/// - Joining a live stream (subscriber role)
/// - PK battles
/// - Audio/video rooms
class AgoraTokenService extends GetxService {
  late final Dio _dio;
  final String _baseUrl = const String.fromEnvironment(
    'AGORA_TOKEN_SERVER_URL',
    defaultValue: 'https://your-api.com/api/agora',
  );

  @override
  void onInit() {
    super.onInit();
    _initDio();
  }

  void _initDio() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
      },
    ),);

    // Add interceptor for authentication
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        try {
          final user = await ParseUser.currentUser() as ParseUser?;
          if (user != null && user.sessionToken != null) {
            options.headers['Authorization'] = 'Bearer ${user.sessionToken}';
          }
        } catch (e) {
          debugPrint('[AgoraTokenService] Error getting auth token: $e');
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        debugPrint('[AgoraTokenService] Request error: ${error.message}');
        return handler.next(error);
      },
    ),);
  }

  /// Generate a token for publishing (host)
  ///
  /// [channelName] - The Agora channel name
  /// [uid] - The user's Agora UID (use 0 for auto-assignment)
  ///
  /// Returns a map containing:
  /// - token: The Agora RTC token
  /// - channelName: The channel name
  /// - uid: The assigned UID
  /// - appId: The Agora App ID
  /// - expiresAt: Token expiry timestamp
  Future<Map<String, dynamic>?> generatePublisherToken({
    required String channelName,
    int uid = 0,
  }) async {
    return _generateToken(
      channelName: channelName,
      uid: uid,
      role: 'publisher',
    );
  }

  /// Generate a token for subscribing (viewer)
  ///
  /// [channelName] - The Agora channel name
  /// [uid] - The user's Agora UID (use 0 for auto-assignment)
  ///
  /// Returns a map containing token details
  Future<Map<String, dynamic>?> generateSubscriberToken({
    required String channelName,
    int uid = 0,
  }) async {
    return _generateToken(
      channelName: channelName,
      uid: uid,
      role: 'subscriber',
    );
  }

  /// Internal method to generate token
  Future<Map<String, dynamic>?> _generateToken({
    required String channelName,
    required int uid,
    required String role,
  }) async {
    if (_baseUrl == 'https://your-api.com/api/agora') {
      debugPrint(
        '[AgoraTokenService] AGORA_TOKEN_SERVER_URL is not configured. '
        'Set it via --dart-define=AGORA_TOKEN_SERVER_URL=<your_token_server_url>. '
        'Token generation is disabled until this is set.',
      );
      return null;
    }
    try {
      final response = await _dio.post(
        '/token',
        data: {
          'channelName': channelName,
          'uid': uid,
          'role': role,
        },
      );

      if (response.statusCode == 200) {
        debugPrint('[AgoraTokenService] Token generated successfully');
        return response.data as Map<String, dynamic>;
      } else {
        debugPrint(
            '[AgoraTokenService] Token generation failed: ${response.statusCode}',);
        return null;
      }
    } on DioException catch (e) {
      debugPrint('[AgoraTokenService] DioException: ${e.message}');
      if (e.response != null) {
        debugPrint('[AgoraTokenService] Error response: ${e.response?.data}');
      }
      return null;
    } catch (e) {
      debugPrint('[AgoraTokenService] Unexpected error: $e');
      return null;
    }
  }

  /// Refresh an existing token
  ///
  /// Call this when the token is about to expire (e.g., 5 minutes before expiry)
  Future<Map<String, dynamic>?> refreshToken({
    required String channelName,
    required int uid,
    required String role,
  }) async {
    try {
      final response = await _dio.post(
        '/refresh-token',
        data: {
          'channelName': channelName,
          'uid': uid,
          'role': role,
        },
      );

      if (response.statusCode == 200) {
        debugPrint('[AgoraTokenService] Token refreshed successfully');
        return response.data as Map<String, dynamic>;
      } else {
        debugPrint(
            '[AgoraTokenService] Token refresh failed: ${response.statusCode}',);
        return null;
      }
    } on DioException catch (e) {
      debugPrint('[AgoraTokenService] DioException: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('[AgoraTokenService] Unexpected error: $e');
      return null;
    }
  }

  /// Validate if a channel name is available
  Future<bool> validateChannelName(String channelName) async {
    try {
      final response = await _dio.post(
        '/validate-channel',
        data: {'channelName': channelName},
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return data['available'] as bool? ?? false;
      }
      return false;
    } catch (e) {
      debugPrint('[AgoraTokenService] Channel validation error: $e');
      return false;
    }
  }

  /// Check if token is about to expire (within 5 minutes)
  bool isTokenExpiringSoon(int expiresAt) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final timeUntilExpiry = expiresAt - now;
    return timeUntilExpiry < 300; // 5 minutes
  }

  /// Calculate time until token expires (in seconds)
  int timeUntilExpiry(int expiresAt) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    // Use max(0, …) — int.clamp requires int bounds; double.infinity causes TypeError
    final diff = expiresAt - now;
    return diff < 0 ? 0 : diff;
  }
}
