import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/constants/agora_config.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../wallet/controllers/wallet_controller.dart';

enum MatchStatus {
  idle,
  searching,
  matched,
  inCall,
  ended,
}

enum MatchType {
  video,
  voice,
}

class RandomMatchController extends GetxController {
  // Agora RTC Engine
  RtcEngine? _engine;

  // Match state
  final Rx<MatchStatus> matchStatus = MatchStatus.idle.obs;
  final Rx<MatchType> matchType = MatchType.video.obs;
  final Rx<UserModel?> matchedUser = Rx<UserModel?>(null);
  final RxString matchFilter = 'all'.obs;
  final RxInt searchSeconds = 0.obs;
  final RxInt callDurationSeconds = 0.obs;
  final RxBool isLocalVideoMuted = false.obs;
  final RxBool isLocalAudioMuted = false.obs;
  final RxBool isFrontCamera = true.obs;

  // Matchmaking queue
  final RxString queueId = ''.obs;
  Timer? _searchTimer;
  Timer? _callTimer;

  // Match costs (coins per match attempt)
  static const int videoMatchCost = 10;
  static const int voiceMatchCost = 5;

  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    _initAgoraEngine();
  }

  /// Initialize Agora RTC Engine
  Future<void> _initAgoraEngine() async {
    try {
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(const RtcEngineContext(
        appId: AgoraConfig.appId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ),);

      // Register event handlers
      _engine!.registerEventHandler(RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          debugPrint('Joined random match channel: ${connection.channelId}');
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          debugPrint('Remote user joined: $remoteUid');
        },
        onUserOffline: (connection, remoteUid, reason) {
          debugPrint('Remote user offline: $remoteUid');
          _handleRemoteUserLeft();
        },
        onError: (err, msg) {
          debugPrint('Agora error: $err - $msg');
          Get.snackbar('Connection Error', 'Failed to connect to call',
              backgroundColor: AppColors.error,);
        },
      ),);

      // Enable video for video calls
      await _engine!.enableVideo();
      await _engine!.startPreview();
    } catch (e) {
      debugPrint('Failed to initialize Agora: $e');
    }
  }

  /// Start matchmaking
  Future<void> startMatching() async {
    try {
      // Validate user is logged in
      final user = Get.find<AuthController>().currentUser.value;
      if (user == null) {
        Get.snackbar('Login Required', 'Please login to use random match',
            backgroundColor: AppColors.error,);
        return;
      }

      // Deduct coins based on match type
      final cost =
          matchType.value == MatchType.video ? videoMatchCost : voiceMatchCost;

      final wallet = Get.find<WalletController>();
      if (wallet.coins.value < cost) {
        Get.snackbar(
          'Insufficient Coins',
          'You need $cost coins to start a ${matchType.value.name} match',
          backgroundColor: AppColors.error,
        );
        return;
      }

      // Deduct coins
      if (_isMock) {
        Get.find<MockService>().deductCoins(cost);
        wallet.coins.value -= cost;
      }

      // Start searching
      matchStatus.value = MatchStatus.searching;
      searchSeconds.value = 0;
      matchedUser.value = null;

      // Generate queue ID
      queueId.value =
          'queue_${user.uid}_${DateTime.now().millisecondsSinceEpoch}';

      // Start search timer
      _startSearchTimer();

      // Simulate matchmaking (in production, this would use Firestore queue)
      _findMatch();
    } catch (e) {
      debugPrint('Error starting match: $e');
      Get.snackbar('Error', 'Failed to start matchmaking',
          backgroundColor: AppColors.error,);
      matchStatus.value = MatchStatus.idle;
    }
  }

  /// Find a match (mock implementation)
  Future<void> _findMatch() async {
    // In production, this would:
    // 1. Add user to Firestore matchmaking queue with filters
    // 2. Listen for match assignments from server
    // 3. Handle match timeout after 30 seconds

    if (_isMock) {
      // Simulate search delay (2-6 seconds)
      final delay = Duration(seconds: 2 + (DateTime.now().second % 5));
      await Future.delayed(delay);

      // Check if still searching
      if (matchStatus.value != MatchStatus.searching) return;

      // Find random user from mock data
      final users = MockData.users;
      final currentUser = Get.find<AuthController>().currentUser.value;
      final availableUsers =
          users.where((u) => u.uid != currentUser?.uid).toList();

      if (availableUsers.isEmpty) {
        _handleMatchTimeout();
        return;
      }

      // Apply filters
      List<UserModel> filteredUsers = availableUsers;
      if (matchFilter.value == 'verified') {
        filteredUsers = availableUsers.where((u) => u.isVerified).toList();
      }

      if (filteredUsers.isEmpty) {
        _handleMatchTimeout();
        return;
      }

      // Select random user
      final randomUser =
          filteredUsers[DateTime.now().millisecond % filteredUsers.length];
      matchedUser.value = randomUser;
      matchStatus.value = MatchStatus.matched;

      // Stop search timer
      _searchTimer?.cancel();
    }
  }

  /// Start search timer
  void _startSearchTimer() {
    _searchTimer?.cancel();
    _searchTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (matchStatus.value != MatchStatus.searching) {
        timer.cancel();
        return;
      }

      searchSeconds.value++;

      // Timeout after 30 seconds
      if (searchSeconds.value >= 30) {
        timer.cancel();
        _handleMatchTimeout();
      }
    });
  }

  /// Handle match timeout
  void _handleMatchTimeout() {
    matchStatus.value = MatchStatus.idle;
    searchSeconds.value = 0;
    Get.snackbar(
      'No Match Found',
      'Could not find a match. Please try again.',
      backgroundColor: AppColors.error,
      duration: const Duration(seconds: 3),
    );
  }

  /// Cancel search
  void cancelSearch() {
    _searchTimer?.cancel();
    matchStatus.value = MatchStatus.idle;
    searchSeconds.value = 0;
    queueId.value = '';
  }

  /// Start call with matched user
  Future<void> startCall() async {
    try {
      if (matchedUser.value == null) return;

      matchStatus.value = MatchStatus.inCall;
      callDurationSeconds.value = 0;

      // Generate channel name
      final user = Get.find<AuthController>().currentUser.value;
      if (user == null) return;

      final channelName =
          _generateChannelName(user.uid, matchedUser.value!.uid);

      // Join Agora channel
      if (_engine != null) {
        // Enable video/audio based on match type
        if (matchType.value == MatchType.video) {
          await _engine!.enableVideo();
          await _engine!.startPreview();
        } else {
          await _engine!.disableVideo();
        }

        // Join channel
        await _engine!.joinChannel(
          token: '',
          channelId: channelName,
          uid: int.parse(user.uid.hashCode.toString().substring(0, 8)),
          options: const ChannelMediaOptions(
            clientRoleType: ClientRoleType.clientRoleBroadcaster,
            channelProfile: ChannelProfileType.channelProfileCommunication,
          ),
        );
      }

      // Start call timer
      _startCallTimer();

      Get.snackbar(
        'Call Started',
        'Connected with ${matchedUser.value!.displayName}',
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      debugPrint('Error starting call: $e');
      Get.snackbar('Error', 'Failed to start call',
          backgroundColor: AppColors.error,);
      matchStatus.value = MatchStatus.matched;
    }
  }

  /// Generate channel name for two users
  String _generateChannelName(String uid1, String uid2) {
    final ids = [uid1, uid2]..sort();
    return 'random_match_${ids[0]}_${ids[1]}';
  }

  /// Start call timer
  void _startCallTimer() {
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (matchStatus.value != MatchStatus.inCall) {
        timer.cancel();
        return;
      }
      callDurationSeconds.value++;
    });
  }

  /// End call
  Future<void> endCall() async {
    try {
      // Leave Agora channel
      if (_engine != null) {
        await _engine!.leaveChannel();
        await _engine!.stopPreview();
      }

      _callTimer?.cancel();
      matchStatus.value = MatchStatus.ended;

      // Show call summary
      final duration = _formatDuration(callDurationSeconds.value);
      Get.snackbar(
        'Call Ended',
        'Call duration: $duration',
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 3),
      );

      // Reset state after delay
      await Future.delayed(const Duration(seconds: 2));
      matchStatus.value = MatchStatus.idle;
      matchedUser.value = null;
      callDurationSeconds.value = 0;
    } catch (e) {
      debugPrint('Error ending call: $e');
      matchStatus.value = MatchStatus.idle;
    }
  }

  /// Handle remote user left
  void _handleRemoteUserLeft() {
    Get.snackbar(
      'User Left',
      '${matchedUser.value?.displayName ?? "User"} has left the call',
      backgroundColor: AppColors.error,
      duration: const Duration(seconds: 2),
    );
    endCall();
  }

  /// Toggle local video
  Future<void> toggleVideo() async {
    if (_engine == null) return;
    isLocalVideoMuted.value = !isLocalVideoMuted.value;
    await _engine!.muteLocalVideoStream(isLocalVideoMuted.value);
  }

  /// Toggle local audio
  Future<void> toggleAudio() async {
    if (_engine == null) return;
    isLocalAudioMuted.value = !isLocalAudioMuted.value;
    await _engine!.muteLocalAudioStream(isLocalAudioMuted.value);
  }

  /// Switch camera
  Future<void> switchCamera() async {
    if (_engine == null) return;
    isFrontCamera.value = !isFrontCamera.value;
    await _engine!.switchCamera();
  }

  /// Set match type
  void setMatchType(MatchType type) {
    if (matchStatus.value != MatchStatus.idle) return;
    matchType.value = type;
  }

  /// Set match filter
  void setMatchFilter(String filter) {
    if (matchStatus.value != MatchStatus.idle) return;
    matchFilter.value = filter;
  }

  /// Format duration
  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  /// Get formatted call duration
  String get formattedCallDuration =>
      _formatDuration(callDurationSeconds.value);

  @override
  void onClose() {
    _searchTimer?.cancel();
    _callTimer?.cancel();
    _engine?.leaveChannel();
    _engine?.release();
    super.onClose();
  }
}

