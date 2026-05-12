import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:sashlive/core/constants/agora_config.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/gift_model.dart';
import 'package:sashlive/core/models/live_model.dart';
import 'package:sashlive/core/models/message_model.dart';
import 'package:sashlive/core/services/agora_token_service.dart';
import 'package:sashlive/core/services/analytics_service.dart';
import 'package:sashlive/core/services/monitoring_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';

/// Controller for live streaming functionality
///
/// Handles:
/// - Starting/stopping live streams
/// - Joining/leaving as viewer
/// - Real-time comments
/// - Gift sending
/// - Viewer management
/// - PK battles
class LiveController extends GetxController {
  // Services
  String? get _currentUserId =>
      Get.find<AuthController>().currentUser.value?.uid;
  late final AgoraTokenService _tokenService;

  // Safe getter — MockService is only registered when MockService.enabled is true.
  // Using Get.find unconditionally at field-init time crashes in production.
  MockService? get _mockService =>
      MockService.enabled && Get.isRegistered<MockService>()
          ? Get.find<MockService>()
          : null;

  bool get _isMock => MockService.enabled;

  // Agora Engine
  RtcEngine? _engine;

  /// Public getter for the Agora engine (used by video view widgets)
  RtcEngine? get engine => _engine;

  // State
  final Rx<LiveModel?> currentLive = Rx<LiveModel?>(null);
  final RxBool isHost = false.obs;
  final RxBool isLive = false.obs;
  final RxBool isMuted = false.obs;
  final RxBool isCameraOff = false.obs;
  final RxBool isFrontCamera = true.obs;
  final RxInt viewerCount = 0.obs;
  final RxInt likeCount = 0.obs;
  final RxInt totalGifts = 0.obs;

  // Comments
  final RxList<MessageModel> comments = <MessageModel>[].obs;
  final RxInt unreadComments = 0.obs;

  // Viewers
  final RxList<int> remoteUids = <int>[].obs;
  final RxMap<int, String> viewerNames = <int, String>{}.obs;

  // PK Battle
  final RxBool isPkMode = false.obs;
  final Rx<LiveModel?> pkOpponent = Rx<LiveModel?>(null);
  final RxInt myPkScore = 0.obs;
  final RxInt opponentPkScore = 0.obs;
  final RxInt pkTimeRemaining = 0.obs;
  Timer? _pkTimer;
  StreamSubscription<Map<String, dynamic>?>? _pkSubscription;

  // Network Quality
  final RxInt currentNetworkQuality = 0.obs; // 0=unknown, 1=excellent, 5=down

  // RTMP & Screen Share
  final RxBool isRtmpStreaming = false.obs;
  final RxBool isScreenSharing = false.obs;
  final RxBool isRecording = false.obs;
  final RxInt recordingDurationSeconds = 0.obs;
  final RxList<Map<String, dynamic>> autoClips = <Map<String, dynamic>>[].obs;
  Timer? _recordingTimer;

  // ── Additional live features ──────────────────────────────────────────────
  // Aliases / convenience getters used by screens
  RxList<MessageModel> get liveComments => comments;
  RxBool get pkActive => isPkMode;

  /// Formatted PK time string (e.g. "4:59") — updated by screens or the PK timer.
  final RxString pkTimeLeft = '5:00'.obs;
  RxInt get pkHostScore => myPkScore;
  RxInt get pkOpponentScore => opponentPkScore;

  // Gift animations queue
  final RxList<GiftModel> giftAnimations = <GiftModel>[].obs;

  // Session stats
  final RxInt sessionGiftsReceived = 0.obs;
  final RxInt sessionDurationSeconds = 0.obs;
  final RxList<Map<String, dynamic>> topContributors =
      <Map<String, dynamic>>[].obs;
  final RxInt sessionCoinsEarned = 0.obs;
  final RxDouble sessionEarningsUSD = 0.0.obs;

  // Live tasks
  final RxList<Map<String, dynamic>> liveTasks = <Map<String, dynamic>>[].obs;

  // Gift combo overlay
  final RxBool showGiftCombo = false.obs;
  final RxInt giftComboCount = 0.obs;
  final RxString giftComboName = ''.obs;

  // Lucky bag
  final RxBool luckyBagActive = false.obs;
  final RxInt luckyBagTotalCoins = 0.obs;
  final RxInt luckyBagTotal = 0.obs;
  final RxInt luckyBagClaimed = 0.obs;

  // Treasure box
  final RxBool treasureBoxActive = false.obs;
  final RxInt treasureBoxKeysRequired = 3.obs;
  final RxInt treasureBoxKeys = 0.obs;

  // Token management
  String? _currentToken;
  int? _tokenExpiresAt;
  Timer? _tokenRefreshTimer;

  // Stream subscriptions
  StreamSubscription<Map<String, dynamic>?>? _liveSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _commentsSubscription;

  // Pagination for live streams list
  final RxList<LiveModel> liveStreamsList = <LiveModel>[].obs;
  final RxBool isLoadingStreams = false.obs;
  final RxBool hasMoreStreams = true.obs;
  static const int _streamsPageSize = 20;

  @override
  void onInit() {
    super.onInit();
    if (!MockService.enabled) {
      _tokenService = Get.find<AgoraTokenService>();
    }
  }

  @override
  void onClose() {
    _cleanup();
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // Host Functions
  // ---------------------------------------------------------------------------

  /// Start a live stream
  Future<bool> startLive({
    required String title,
    String? coverImage,
    LiveType type = LiveType.public,
    String? password,
  }) async {
    try {
      if (MockService.enabled) {
        return _startLiveMock(
          title: title,
          type: type,
          coverImage: coverImage,
          password: password,
        );
      }

      return await Get.find<MonitoringService>().timeFunction(
        'live_stream_start',
        () async {
          // Request permissions
          final permissionsGranted = await _requestPermissions();
          if (!permissionsGranted) {
            Get.snackbar('Error', 'Camera and microphone permissions required');
            return false;
          }

          // Generate channel name
          final channelName = AgoraConfig.channelForLive(
            DateTime.now().millisecondsSinceEpoch.toString(),
          );

          // Get Agora token
          final tokenData = await _tokenService.generatePublisherToken(
            channelName: channelName,
            uid: 0, // Let Agora assign UID
          );

          if (tokenData == null) {
            Get.snackbar('Error', 'Failed to generate streaming token');
            return false;
          }

          _currentToken = tokenData['token'] as String?;
          _tokenExpiresAt = (tokenData['expiresAt'] as num?)?.toInt();

          // Initialize Agora engine
          await _initAgoraEngine();

          // Join channel
          await _engine!.joinChannel(
            token: _currentToken!,
            channelId: channelName,
            uid: (tokenData['uid'] as num?)?.toInt() ?? 0,
            options: const ChannelMediaOptions(
              channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
              clientRoleType: ClientRoleType.clientRoleBroadcaster,
            ),
          );

          // Create live document in Parse
          final uid = _currentUserId;
          if (uid == null) return false;

          final hostName =
              Get.find<AuthController>().currentUser.value?.username ?? 'Host';

          final data = {
            'hostId': uid,
            'hostName': hostName,
            'hostAvatar': '',
            'title': title,
            'coverImage': coverImage ?? '',
            'type': type.name,
            'status': 'live',
            'viewerCount': 0,
            'likeCount': 0,
            'totalGifts': 0,
            'agoraChannel': channelName,
            'agoraToken': _currentToken,
            'startedAt': DateTime.now().toIso8601String(),
            'password': password,
            'isPrivate': password != null,
          };

          final liveId = await ParseRepository.to.addDoc('Live', data);
          if (liveId == null) throw Exception('Failed to create live');

          // Load live model
          final liveData = await ParseRepository.to.getDoc('Live', liveId);
          if (liveData != null) {
            currentLive.value =
                LiveModel.fromMap(liveData..addAll({'id': liveId}));
          }
          isHost.value = true;
          isLive.value = true;

          // Start listening to live updates
          _listenToLiveUpdates(liveId);

          // Start listening to comments
          _listenToComments(liveId);

          // Schedule token refresh
          _scheduleTokenRefresh(
              channelName, (tokenData['uid'] as num?)?.toInt() ?? 0);

          debugPrint('[LiveController] Live stream started: $liveId');

          // Track analytics
          if (Get.isRegistered<AnalyticsService>()) {
            Get.find<AnalyticsService>().logLiveStreamStart(
              liveId: liveId,
              title: title,
              type: type.name,
            );
          }

          return true;
        },
        description: 'Host starting stream: $title',
      );
    } catch (e, s) {
      Get.find<MonitoringService>()
          .reportError(e, s, hint: 'start_live_failed');
      debugPrint('[LiveController] Error starting live: $e');
      Get.snackbar('Error', 'Failed to start live stream');
      return false;
    }
  }

  /// End the live stream
  Future<void> endLive() async {
    try {
      if (MockService.enabled) {
        await _mockService!.endLive(currentLive.value!.id);
        _cleanup();
        return;
      }

      if (currentLive.value == null) return;

      await Get.find<MonitoringService>().timeFunction(
        'live_stream_end',
        () async {
          // Leave channel
          await _engine?.leaveChannel();

          // Update Parse
          await ParseRepository.to.updateDoc('Live', currentLive.value!.id, {
            'status': 'ended',
            'endedAt': DateTime.now().toIso8601String(),
          });

          // Cleanup
          _cleanup();
        },
        description: 'Host ending stream: ${currentLive.value?.id}',
      );

      debugPrint('[LiveController] Live stream ended');

      // Track analytics
      if (Get.isRegistered<AnalyticsService>()) {
        Get.find<AnalyticsService>().logLiveStreamEnd(
          liveId: currentLive.value?.id ?? '',
          duration: sessionDurationSeconds.value,
          viewerCount: viewerCount.value,
          totalGifts: totalGifts.value,
        );
      }

      Get.back();
    } catch (e, s) {
      Get.find<MonitoringService>().reportError(e, s, hint: 'end_live_failed');
      debugPrint('[LiveController] Error ending live: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Viewer Functions
  // ---------------------------------------------------------------------------

  /// Join a live stream as viewer
  Future<bool> joinLive(String liveId) async {
    try {
      if (MockService.enabled) {
        return await _joinLiveMock(liveId);
      }

      return await Get.find<MonitoringService>().timeFunction(
        'live_stream_join',
        () async {
          // Get live data
          final liveData = await ParseRepository.to.getDoc('Live', liveId);
          if (liveData == null) {
            Get.snackbar('Error', 'Live stream not found');
            return false;
          }

          final live = LiveModel.fromMap(liveData..addAll({'id': liveId}));

          if (live.status != LiveStatus.live) {
            Get.snackbar('Error', 'This live stream has ended');
            return false;
          }

          // Check password for private streams
          if (live.isPrivate && live.password != null) {
            // Show password dialog (implement in UI)
            // For now, just fail
            Get.snackbar('Error', 'This is a private stream');
            return false;
          }

          // Get Agora token
          final tokenData = await _tokenService.generateSubscriberToken(
            channelName: live.agoraChannel,
            uid: 0,
          );

          if (tokenData == null) {
            Get.snackbar('Error', 'Failed to join stream');
            return false;
          }

          _currentToken = tokenData['token'] as String?;
          _tokenExpiresAt = (tokenData['expiresAt'] as num?)?.toInt();

          // Initialize Agora engine
          await _initAgoraEngine();

          // Join channel
          await _engine!.joinChannel(
            token: _currentToken!,
            channelId: live.agoraChannel,
            uid: (tokenData['uid'] as num?)?.toInt() ?? 0,
            options: const ChannelMediaOptions(
              channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
              clientRoleType: ClientRoleType.clientRoleAudience,
            ),
          );

          currentLive.value = live;
          isHost.value = false;
          isLive.value = true;

          // Increment viewer count
          final obj = ParseObject('Live')..objectId = liveId;
          obj.setIncrement('viewerCount', 1);
          await obj.save();

          // Start listening to updates
          _listenToLiveUpdates(liveId);
          _listenToComments(liveId);

          // Schedule token refresh
          _scheduleTokenRefresh(
              live.agoraChannel, (tokenData['uid'] as num?)?.toInt() ?? 0);

          debugPrint('[LiveController] Joined live stream: $liveId');

          // Track analytics
          if (Get.isRegistered<AnalyticsService>()) {
            Get.find<AnalyticsService>().logLiveStreamJoin(liveId);
          }

          return true;
        },
      );
    } catch (e) {
      debugPrint('[LiveController] Error joining live: $e');
      Get.snackbar('Error', 'Failed to join live stream');
      return false;
    }
  }

  /// Leave the live stream
  Future<void> leaveLive() async {
    try {
      if (currentLive.value == null) return;

      if (!MockService.enabled) {
        // Leave channel
        await _engine?.leaveChannel();

        // Decrement viewer count
        if (!isHost.value) {
          final obj = ParseObject('Live')..objectId = currentLive.value!.id;
          obj.setIncrement('viewerCount', -1);
          await obj.save();
        }
      }

      // Cleanup
      _cleanup();

      debugPrint('[LiveController] Left live stream');
      Get.back();
    } catch (e) {
      debugPrint('[LiveController] Error leaving live: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Controls
  // ---------------------------------------------------------------------------

  /// Send a like (heart animation)
  void sendLike() {
    likeCount.value++;
    if (!MockService.enabled && currentLive.value != null) {
      final obj = ParseObject('Live')..objectId = currentLive.value!.id;
      obj.setIncrement('likeCount', 1);
      obj.save().ignore();
    }
  }

  /// Watch live (alias for joinLive — used by screens).
  /// Accepts either a [String] liveId or a [LiveModel] instance.
  Future<bool> watchLive(dynamic liveIdOrModel) {
    final id =
        liveIdOrModel is LiveModel ? liveIdOrModel.id : liveIdOrModel as String;
    return joinLive(id);
  }

  /// Drop a lucky bag for viewers.
  /// Accepts both [coins]/[slots] and the legacy [totalCoins]/[count] aliases.
  void dropLuckyBag({
    int coins = 100,
    int slots = 5,
    int? totalCoins,
    int? count,
  }) {
    luckyBagTotalCoins.value = totalCoins ?? coins;
    luckyBagTotal.value = count ?? slots;
    luckyBagClaimed.value = 0;
    luckyBagActive.value = true;
    Get.log('[LiveController] Lucky bag dropped: $coins coins, $slots slots');
  }

  /// Grab a lucky bag slot
  Future<bool> grabLuckyBag() async {
    if (!luckyBagActive.value) return false;
    if (luckyBagClaimed.value >= luckyBagTotal.value) return false;
    luckyBagClaimed.value++;
    if (luckyBagClaimed.value >= luckyBagTotal.value) {
      luckyBagActive.value = false;
    }
    return true;
  }

  /// Open treasure box
  Future<bool> openTreasureBox() async {
    if (!treasureBoxActive.value) return false;
    if (treasureBoxKeys.value < treasureBoxKeysRequired.value) return false;
    treasureBoxKeys.value = 0;
    treasureBoxActive.value = false;
    Get.snackbar('Treasure Box!', 'You opened the treasure box!');
    return true;
  }

  /// Claim a live task reward.
  /// Accepts either a task [String] id or an [int] index.
  Future<void> claimTask(dynamic taskIdOrIndex) async {
    final String taskId;
    if (taskIdOrIndex is int) {
      if (taskIdOrIndex < 0 || taskIdOrIndex >= liveTasks.length) return;
      taskId = (liveTasks[taskIdOrIndex])['id'] as String? ?? '$taskIdOrIndex';
    } else {
      taskId = taskIdOrIndex as String;
    }
    final idx = liveTasks.indexWhere((t) => t['id'] == taskId);
    if (idx == -1) return;
    liveTasks[idx] = {...liveTasks[idx], 'claimed': true};
    Get.snackbar('Task Claimed!', 'Reward collected!');
  }

  /// Toggle microphone
  Future<void> toggleMute() async {
    if (_engine == null) return;

    isMuted.value = !isMuted.value;
    await _engine!.muteLocalAudioStream(isMuted.value);
    debugPrint('[LiveController] Muted: ${isMuted.value}');
  }

  /// Toggle camera
  Future<void> toggleCamera() async {
    if (_engine == null) return;

    isCameraOff.value = !isCameraOff.value;
    await _engine!.muteLocalVideoStream(isCameraOff.value);
    debugPrint('[LiveController] Camera off: ${isCameraOff.value}');
  }

  /// Switch camera
  Future<void> switchCamera() async {
    if (_engine == null) return;

    await _engine!.switchCamera();
    isFrontCamera.value = !isFrontCamera.value;
    debugPrint('[LiveController] Front camera: ${isFrontCamera.value}');
  }

  // ---------------------------------------------------------------------------
  // PK Battle Functions
  // ---------------------------------------------------------------------------

  /// Start PK battle with another host
  Future<bool> startPkBattle(
    String opponentLiveId, [
    String? opponentName,
  ]) async {
    if (!isHost.value || currentLive.value == null) {
      Get.snackbar('Error', 'Only hosts can start PK battles');
      return false;
    }

    try {
      if (MockService.enabled) {
        return _startPkBattleMock(opponentLiveId);
      }

      // Get opponent's live stream
      final opponentData =
          await ParseRepository.to.getDoc('Live', opponentLiveId);
      if (opponentData == null) {
        Get.snackbar('Error', 'Opponent stream not found');
        return false;
      }

      final opponent =
          LiveModel.fromMap(opponentData..addAll({'id': opponentLiveId}));

      if (opponent.status != LiveStatus.live) {
        Get.snackbar('Error', 'Opponent is not live');
        return false;
      }

      // Create PK battle document
      final pkData = {
        'host1Id': currentLive.value!.id,
        'host1Name': currentLive.value!.hostName,
        'host1Score': 0,
        'host2Id': opponentLiveId,
        'host2Name': opponent.hostName,
        'host2Score': 0,
        'status': 'pending',
        'duration': 300, // 5 minutes
        'createdAt': DateTime.now().toIso8601String(),
      };
      final pkId = await ParseRepository.to.addDoc('PkBattle', pkData);
      if (pkId == null) throw Exception('Failed to create PK battle');

      // Send PK invitation to opponent
      await ParseRepository.to.updateDoc('Live', opponentLiveId, {
        'pkInvitation': {
          'battleId': pkId,
          'fromId': currentLive.value!.id,
          'fromName': currentLive.value!.hostName,
        },
      });

      Get.snackbar(
        'PK Invitation Sent',
        'Waiting for ${opponent.hostName} to accept...',
      );

      // Listen for acceptance
      _listenToPkBattle(pkId);

      return true;
    } catch (e) {
      debugPrint('[LiveController] Error starting PK battle: $e');
      Get.snackbar('Error', 'Failed to start PK battle');
      return false;
    }
  }

  /// Accept PK battle invitation
  Future<bool> acceptPkBattle(String battleId) async {
    if (!isHost.value || currentLive.value == null) return false;

    try {
      if (MockService.enabled) {
        return _acceptPkBattleMock(battleId);
      }

      // Update battle status
      await ParseRepository.to.updateDoc('PkBattle', battleId, {
        'status': 'active',
        'startedAt': DateTime.now().toIso8601String(),
      });

      // Start PK mode
      isPkMode.value = true;
      pkTimeRemaining.value = 300; // 5 minutes

      // Listen to battle updates
      _listenToPkBattle(battleId);

      // Start PK timer
      _startPkTimer();

      Get.snackbar('PK Battle Started!', 'Battle for 5 minutes!');
      return true;
    } catch (e) {
      debugPrint('[LiveController] Error accepting PK battle: $e');
      return false;
    }
  }

  /// Decline PK battle invitation
  Future<void> declinePkBattle(String battleId) async {
    try {
      if (!MockService.enabled) {
        await ParseRepository.to.updateDoc('PkBattle', battleId, {
          'status': 'declined',
        });
      }

      Get.snackbar('PK Battle Declined', 'You declined the battle');
    } catch (e) {
      debugPrint('[LiveController] Error declining PK battle: $e');
    }
  }

  /// End PK battle
  Future<void> endPkBattle() async {
    if (!isPkMode.value) return;

    try {
      _pkTimer?.cancel();
      isPkMode.value = false;

      // Determine winner
      final isWinner = myPkScore.value > opponentPkScore.value;
      final isDraw = myPkScore.value == opponentPkScore.value;

      String message;
      if (isDraw) {
        message = 'PK Battle Draw! Both scored ${myPkScore.value}';
      } else if (isWinner) {
        message =
            'You Won! Score: ${myPkScore.value} vs ${opponentPkScore.value}';
        await awardPkWinnerCoins();
      } else {
        message =
            'You Lost! Score: ${myPkScore.value} vs ${opponentPkScore.value}';
      }

      Get.snackbar('PK Battle Ended', message);

      // Reset PK state
      pkOpponent.value = null;
      myPkScore.value = 0;
      opponentPkScore.value = 0;
      pkTimeRemaining.value = 0;
    } catch (e) {
      debugPrint('[LiveController] Error ending PK battle: $e');
    }
  }

  /// Award coins to PK winner
  Future<void> awardPkWinnerCoins() async {
    try {
      final bonus = (myPkScore.value * 0.1).toInt(); // 10% of score as bonus

      if (!MockService.enabled) {
        final uid = _currentUserId;
        if (uid != null) {
          final obj = ParseObject('User')..objectId = uid;
          obj.setIncrement('coins', bonus);
          await obj.save();
        }
      }

      Get.snackbar('Bonus Coins!', 'You earned $bonus coins for winning!');
    } catch (e) {
      debugPrint('[LiveController] Error awarding PK coins: $e');
    }
  }

  /// Listen to PK battle updates
  void _listenToPkBattle(String battleId) {
    _pkSubscription =
        ParseRepository.to.docStream('PkBattle', battleId).listen((snapshot) {
      if (snapshot != null) {
        final data = snapshot;

        // Update scores
        final isHost1 = data['host1Id'] == currentLive.value!.id;
        myPkScore.value =
            (isHost1 ? data['host1Score'] : data['host2Score']) as int? ?? 0;
        opponentPkScore.value =
            (isHost1 ? data['host2Score'] : data['host1Score']) as int? ?? 0;

        // Check if battle started
        if (data['status'] == 'active' && !isPkMode.value) {
          isPkMode.value = true;
          _startPkTimer();
        }

        // Check if battle ended
        if (data['status'] == 'ended') {
          endPkBattle();
        }
      }
    });
  }

  /// Start PK timer
  void _startPkTimer() {
    _pkTimer?.cancel();
    _pkTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (pkTimeRemaining.value > 0) {
        pkTimeRemaining.value--;
      } else {
        timer.cancel();
        endPkBattle();
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Comments
  // ---------------------------------------------------------------------------

  /// Send a comment
  Future<void> sendComment(String text) async {
    if (currentLive.value == null || text.trim().isEmpty) return;

    try {
      if (MockService.enabled) {
        _mockService!.sendMessage(currentLive.value!.id, text);
        return;
      }

      final uid = _currentUserId;
      if (uid == null) return;

      final hostName =
          Get.find<AuthController>().currentUser.value?.username ?? 'User';

      await ParseRepository.to.addDoc('Comment', {
        'liveId': currentLive.value!.id,
        'senderId': uid,
        'senderName': hostName,
        'senderAvatar': '',
        'content': text,
        'createdAt': DateTime.now().toIso8601String(),
      });

      debugPrint('[LiveController] Comment sent');
    } catch (e) {
      debugPrint('[LiveController] Error sending comment: $e');
    }
  }

  /// Send a gift
  Future<void> sendGift(GiftModel gift) async {
    if (currentLive.value == null) return;

    try {
      if (MockService.enabled) {
        await _mockService!.sendGift(
          gift.id,
          currentLive.value!.hostId,
          liveId: currentLive.value!.id,
        );

        // Update PK score locally for mock
        if (isPkMode.value) {
          myPkScore.value += gift.coins;
        }

        Get.snackbar('Success', 'Gift sent!');
        return;
      }

      final uid = _currentUserId;
      if (uid == null) return;

      // Call Cloud Function for atomic transaction (coins -> diamonds)
      final params = {
        'giftId': gift.id,
        'hostId': currentLive.value!.hostId,
        'liveId': currentLive.value!.id,
      };

      final response =
          await ParseCloudFunction('sendGift').execute(parameters: params);

      if (response.success && response.result != null) {
        Get.snackbar('Success', 'Gift sent!');
        debugPrint(
            '[LiveController] Gift sent via Cloud Function: ${gift.name}');
      } else {
        final errorMsg = response.error?.message ?? 'Failed to send gift';
        Get.snackbar('Error', errorMsg);
        debugPrint('[LiveController] Gift error: $errorMsg');
      }
    } catch (e) {
      debugPrint('[LiveController] Error sending gift: $e');
      Get.snackbar('Error', 'Failed to send gift');
    }
  }

  // ---------------------------------------------------------------------------
  // Private Methods
  // ---------------------------------------------------------------------------

  /// Initialize Agora RTC Engine
  Future<void> _initAgoraEngine() async {
    if (_engine != null) return;

    _engine = createAgoraRtcEngine();
    await _engine!.initialize(
      const RtcEngineContext(
        appId: AgoraConfig.appId,
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
      ),
    );

    // -- Low-Latency Tuning ----------------------------------------------
    // Set low bitrate parameter for reduced latency
    await _engine!
        .setParameters('{"che.video.lowBitRateStreamParameter":true}');

    // Register event handlers
    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          debugPrint('[Agora] Joined channel: ${connection.channelId}');

          // Set low latency mode for host
          if (isHost.value) {
            _engine!.setClientRole(
              role: ClientRoleType.clientRoleBroadcaster,
            );
          }
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          debugPrint('[Agora] User joined: $remoteUid');
          remoteUids.add(remoteUid);
        },
        onUserOffline: (connection, remoteUid, reason) {
          debugPrint('[Agora] User offline: $remoteUid');
          remoteUids.remove(remoteUid);
        },
        onLeaveChannel: (connection, stats) {
          debugPrint('[Agora] Left channel');
        },
        onTokenPrivilegeWillExpire: (connection, token) {
          debugPrint('[Agora] Token will expire, refreshing...');
          _refreshToken();
        },
        // -- Network Quality Monitoring -------------------------------------
        onNetworkQuality: (connection, uid, txQuality, rxQuality) {
          currentNetworkQuality.value = txQuality.index;
          debugPrint(
              '[Agora] Network quality: $txQuality (tx), $rxQuality (rx)');
        },
      ),
    );

    // Enable video
    await _engine!.enableVideo();
    await _engine!.startPreview();
  }

  /// Request camera and microphone permissions
  Future<bool> _requestPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    return cameraStatus.isGranted && micStatus.isGranted;
  }

  /// Listen to live updates
  void _listenToLiveUpdates(String liveId) {
    _liveSubscription =
        ParseRepository.to.docStream('Live', liveId).listen((snapshot) {
      if (snapshot != null) {
        currentLive.value = LiveModel.fromMap(
            {...snapshot, 'id': snapshot['objectId'] ?? liveId});
        viewerCount.value = currentLive.value!.viewerCount;
        likeCount.value = currentLive.value!.likeCount;
        totalGifts.value = currentLive.value!.totalGifts;
      }
    });
  }

  /// Listen to comments
  void _listenToComments(String liveId) {
    _commentsSubscription = ParseRepository.to
        .collectionStream('Comment',
            where: [
              ['liveId', '==', liveId]
            ],
            orderBy: 'createdAt',
            descending: false,
            limit: 50)
        .listen((snapshot) {
      comments.value = snapshot
          .map((doc) => MessageModel.fromMap({...doc, 'id': doc['objectId']}))
          .toList();
      unreadComments.value++;
    });
  }

  /// Schedule token refresh
  void _scheduleTokenRefresh(String channelName, int uid) {
    _tokenRefreshTimer?.cancel();

    if (_tokenExpiresAt == null) return;
    // _tokenService is only initialized in production mode
    if (_isMock) return;

    final timeUntilExpiry = _tokenService.timeUntilExpiry(_tokenExpiresAt!);
    final refreshTime =
        timeUntilExpiry - 300; // Refresh 5 minutes before expiry

    if (refreshTime > 0) {
      _tokenRefreshTimer = Timer(Duration(seconds: refreshTime), () {
        _refreshToken();
      });
    }
  }

  /// Refresh Agora token
  Future<void> _refreshToken() async {
    if (currentLive.value == null || _engine == null) return;

    try {
      final role = isHost.value ? 'publisher' : 'subscriber';
      final tokenData = await _tokenService.refreshToken(
        channelName: currentLive.value!.agoraChannel,
        uid: 0,
        role: role,
      );

      if (tokenData != null) {
        _currentToken = tokenData['token'] as String?;
        _tokenExpiresAt = (tokenData['expiresAt'] as num?)?.toInt();

        await _engine!.renewToken(_currentToken!);

        debugPrint('[LiveController] Token refreshed');

        // Schedule next refresh
        _scheduleTokenRefresh(
          currentLive.value!.agoraChannel,
          (tokenData['uid'] as num?)?.toInt() ?? 0,
        );
      }
    } catch (e) {
      debugPrint('[LiveController] Error refreshing token: $e');
    }
  }

  /// Cleanup resources
  void _cleanup() {
    _tokenRefreshTimer?.cancel();
    _liveSubscription?.cancel();
    _commentsSubscription?.cancel();
    _pkTimer?.cancel();
    _pkSubscription?.cancel();
    _recordingTimer?.cancel();
    _engine?.leaveChannel();
    _engine?.release();
    _engine = null;

    currentLive.value = null;
    isHost.value = false;
    isLive.value = false;
    isMuted.value = false;
    isCameraOff.value = false;
    isPkMode.value = false;
    pkOpponent.value = null;
    myPkScore.value = 0;
    opponentPkScore.value = 0;
    comments.clear();
    remoteUids.clear();
    viewerNames.clear();
    currentNetworkQuality.value = 0;
    isRtmpStreaming.value = false;
    isScreenSharing.value = false;
    isRecording.value = false;
    recordingDurationSeconds.value = 0;
    pinnedProducts.clear();
    featuredProduct.value = {};
  }

  // --------------------------------------------------------------------------
  // Admin & Moderation
  // --------------------------------------------------------------------------

  final RxList<Map<String, dynamic>> _admins = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> _blockedUsers =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> _mutedUsers = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> _viewerList = <Map<String, dynamic>>[].obs;

  List<Map<String, dynamic>> get admins => _admins;
  List<Map<String, dynamic>> get blockedUsers => _blockedUsers;
  List<Map<String, dynamic>> get mutedUsers => _mutedUsers;
  List<Map<String, dynamic>> get viewerList => _viewerList;

  void muteUser(String userId, String userName) {
    if (_isMock) {
      if (!_mutedUsers.any((u) => u['uid'] == userId)) {
        _mutedUsers.add({
          'uid': userId,
          'name': userName,
          'mutedAt': DateTime.now().toIso8601String(),
        });
      }
      Get.snackbar(
        'User Muted',
        '$userName has been muted',
        backgroundColor: Get.theme.colorScheme.secondary,
      );
      return;
    }
    // Firebase: update Firestore live room muted list
  }

  void unmuteUser(String userId) {
    if (_isMock) {
      _mutedUsers.removeWhere((u) => u['uid'] == userId);
      Get.snackbar(
        'User Unmuted',
        'User has been unmuted',
        backgroundColor: Get.theme.colorScheme.primary,
      );
      return;
    }
  }

  void kickUser(String userId, String userName) {
    if (_isMock) {
      remoteUids.removeWhere((uid) => uid.toString() == userId);
      viewerCount.value = remoteUids.length + 1;
      Get.snackbar(
        'User Kicked',
        '$userName has been removed from the stream',
        backgroundColor: Get.theme.colorScheme.error,
      );
      return;
    }
  }

  void banUser(String userId, String userName, String reason) {
    if (_isMock) {
      if (!_blockedUsers.any((u) => u['uid'] == userId)) {
        _blockedUsers.add({
          'uid': userId,
          'name': userName,
          'reason': reason,
          'blockedAt': DateTime.now().toIso8601String(),
        });
      }
      kickUser(userId, userName);
      Get.snackbar(
        'User Banned',
        '$userName has been banned: $reason',
        backgroundColor: Get.theme.colorScheme.error,
      );
      return;
    }
  }

  void unblockUser(String userId) {
    if (_isMock) {
      _blockedUsers.removeWhere((u) => u['uid'] == userId);
      Get.snackbar(
        'User Unblocked',
        'User has been unblocked',
        backgroundColor: Get.theme.colorScheme.primary,
      );
      return;
    }
  }

  void addAdmin(String userId, String userName, String role) {
    if (_isMock) {
      if (!_admins.any((a) => a['uid'] == userId)) {
        _admins.add({
          'uid': userId,
          'name': userName,
          'role': role, // 'Admin' or 'Moderator'
          'addedAt': DateTime.now().toIso8601String(),
        });
      }
      Get.snackbar(
        '$role Added',
        '$userName is now a $role',
        backgroundColor: Get.theme.colorScheme.primary,
      );
      return;
    }
  }

  void removeAdmin(String userId) {
    if (_isMock) {
      final admin = _admins.firstWhereOrNull((a) => a['uid'] == userId);
      if (admin != null) {
        _admins.removeWhere((a) => a['uid'] == userId);
        Get.snackbar(
          'Admin Removed',
          '${admin['name']} is no longer an admin',
          backgroundColor: Get.theme.colorScheme.error,
        );
      }
      return;
    }
  }

  void addMockViewers() {
    if (_isMock && _viewerList.isEmpty) {
      _viewerList.value = [
        {
          'uid': 'viewer_001',
          'name': 'Sofia',
          'avatar': 'https://i.pravatar.cc/150?img=9',
        },
        {
          'uid': 'viewer_002',
          'name': 'Kai',
          'avatar': 'https://i.pravatar.cc/150?img=12',
        },
        {
          'uid': 'viewer_003',
          'name': 'User123',
          'avatar': 'https://i.pravatar.cc/150?img=15',
        },
        {
          'uid': 'viewer_004',
          'name': 'Luna',
          'avatar': 'https://i.pravatar.cc/150?img=5',
        },
        {
          'uid': 'viewer_005',
          'name': 'Alex',
          'avatar': 'https://i.pravatar.cc/150?img=8',
        },
      ];
    }
  }

  // ---------------------------------------------------------------------------
  // Room Settings
  // ---------------------------------------------------------------------------

  // Room settings state
  final RxBool roomAllowComments = true.obs;
  final RxBool roomAllowGifts = true.obs;
  final RxBool roomAllowSharing = true.obs;
  final RxBool roomFollowersOnly = false.obs;
  final RxBool roomSlowMode = false.obs;
  final RxInt roomSlowModeDelay = 5.obs;
  final RxBool roomWordFilter = true.obs;
  final RxBool roomAutoMod = true.obs;
  final RxBool roomShowViewerCount = true.obs;
  final RxBool roomShowGiftEffects = true.obs;
  final RxBool roomShowEntryAnimations = true.obs;
  final RxBool roomPkEnabled = true.obs;
  final RxBool roomCoHostEnabled = true.obs;
  final RxInt roomMaxViewers = 0.obs;
  final RxString roomTheme = 'default'.obs;

  /// Update room settings and persist to Firestore
  Future<void> updateRoomSettings({
    bool allowComments = true,
    bool allowGifts = true,
    bool allowSharing = true,
    bool followersOnly = false,
    bool slowMode = false,
    int slowModeDelay = 5,
    bool wordFilter = true,
    bool autoMod = true,
    bool showViewerCount = true,
    bool showGiftEffects = true,
    bool showEntryAnimations = true,
    bool pkEnabled = true,
    bool coHostEnabled = true,
    int maxViewers = 0,
    String roomTheme = 'default',
  }) async {
    // Update reactive state
    roomAllowComments.value = allowComments;
    roomAllowGifts.value = allowGifts;
    roomAllowSharing.value = allowSharing;
    roomFollowersOnly.value = followersOnly;
    roomSlowMode.value = slowMode;
    roomSlowModeDelay.value = slowModeDelay;
    roomWordFilter.value = wordFilter;
    roomAutoMod.value = autoMod;
    roomShowViewerCount.value = showViewerCount;
    roomShowGiftEffects.value = showGiftEffects;
    roomShowEntryAnimations.value = showEntryAnimations;
    roomPkEnabled.value = pkEnabled;
    roomCoHostEnabled.value = coHostEnabled;
    roomMaxViewers.value = maxViewers;
    this.roomTheme.value = roomTheme;

    // Persist to Parse
    if (!MockService.enabled && currentLive.value != null) {
      try {
        await ParseRepository.to.updateDoc('Live', currentLive.value!.id, {
          'settings': {
            'allowComments': allowComments,
            'allowGifts': allowGifts,
            'allowSharing': allowSharing,
            'followersOnly': followersOnly,
            'slowMode': slowMode,
            'slowModeDelay': slowModeDelay,
            'wordFilter': wordFilter,
            'autoMod': autoMod,
            'showViewerCount': showViewerCount,
            'showGiftEffects': showGiftEffects,
            'showEntryAnimations': showEntryAnimations,
            'pkEnabled': pkEnabled,
            'coHostEnabled': coHostEnabled,
            'maxViewers': maxViewers,
            'roomTheme': roomTheme,
          },
        });
        debugPrint('[LiveController] Room settings updated');
      } catch (e) {
        debugPrint('[LiveController] updateRoomSettings error: $e');
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Recording & Auto-Clipping
  // ---------------------------------------------------------------------------

  /// Start recording the live stream
  Future<bool> startRecording() async {
    if (isRecording.value) return true;
    if (currentLive.value == null) return false;

    try {
      if (MockService.enabled) {
        isRecording.value = true;
        recordingDurationSeconds.value = 0;
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          recordingDurationSeconds.value++;
          // Auto-generate a clip every 60 seconds
          if (recordingDurationSeconds.value % 60 == 0) {
            _generateAutoClip();
          }
        });
        Get.snackbar('🔴 Recording Started', 'Your stream is being recorded',
            backgroundColor: AppColors.liveRed, colorText: Colors.white);
        return true;
      }

      // Production: use Agora Cloud Recording API via Cloud Function
      // The actual recording is handled server-side
      isRecording.value = true;
      recordingDurationSeconds.value = 0;
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        recordingDurationSeconds.value++;
        if (recordingDurationSeconds.value % 60 == 0) {
          _generateAutoClip();
        }
      });

      // Update Parse to mark stream as recording
      if (currentLive.value != null) {
        await ParseRepository.to
            .updateDoc('Live', currentLive.value!.id, {'isRecording': true});
      }

      Get.snackbar('🔴 Recording Started', 'Your stream is being recorded',
          backgroundColor: AppColors.liveRed, colorText: Colors.white);
      return true;
    } catch (e) {
      debugPrint('[LiveController] startRecording error: $e');
      return false;
    }
  }

  /// Stop recording and save the replay
  Future<Map<String, dynamic>?> stopRecording() async {
    if (!isRecording.value) return null;

    try {
      _recordingTimer?.cancel();
      isRecording.value = false;

      final duration = recordingDurationSeconds.value;
      recordingDurationSeconds.value = 0;

      final replayData = {
        'id': 'replay_${DateTime.now().millisecondsSinceEpoch}',
        'liveId': currentLive.value?.id ?? '',
        'title': currentLive.value?.title ?? 'Live Replay',
        'hostId': currentLive.value?.hostId ?? '',
        'duration': duration,
        'recordedAt': DateTime.now().toIso8601String(),
        'status': 'processing',
        'clips': autoClips.length,
      };

      if (!MockService.enabled && currentLive.value != null) {
        await ParseRepository.to
            .updateDoc('Live', currentLive.value!.id, {'isRecording': false});

        // Save replay record
        await ParseRepository.to.addDoc('Replay', {
          ...replayData,
          'createdAt': DateTime.now().toIso8601String(),
        });
      }

      Get.snackbar(
        '✅ Recording Saved',
        'Replay will be available in ${duration > 3600 ? '~30 min' : '~5 min'}',
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );

      return replayData;
    } catch (e) {
      debugPrint('[LiveController] stopRecording error: $e');
      return null;
    }
  }

  /// Toggle recording on/off
  Future<void> toggleRecording() async {
    if (isRecording.value) {
      await stopRecording();
    } else {
      await startRecording();
    }
  }

  /// Generate an auto-clip from the current stream moment
  void _generateAutoClip() {
    if (currentLive.value == null) return;

    final clip = {
      'id': 'clip_${DateTime.now().millisecondsSinceEpoch}',
      'liveId': currentLive.value!.id,
      'startTime': recordingDurationSeconds.value - 60,
      'endTime': recordingDurationSeconds.value,
      'duration': 60,
      'title': 'Auto Clip ${autoClips.length + 1}',
      'createdAt': DateTime.now().toIso8601String(),
      'highlights': _detectHighlights(),
    };

    autoClips.add(clip);
    debugPrint('[LiveController] Auto-clip generated: ${clip['id']}');
  }

  /// Manually create a clip of the last N seconds
  Future<Map<String, dynamic>?> createManualClip(
      {int durationSeconds = 30}) async {
    if (!isRecording.value || currentLive.value == null) {
      Get.snackbar('Error', 'Recording must be active to create clips',
          backgroundColor: AppColors.error);
      return null;
    }

    final clip = {
      'id': 'clip_${DateTime.now().millisecondsSinceEpoch}',
      'liveId': currentLive.value!.id,
      'startTime': (recordingDurationSeconds.value - durationSeconds)
          .clamp(0, recordingDurationSeconds.value),
      'endTime': recordingDurationSeconds.value,
      'duration': durationSeconds,
      'title': 'Clip at ${_formatDuration(recordingDurationSeconds.value)}',
      'isManual': true,
      'createdAt': DateTime.now().toIso8601String(),
    };

    autoClips.add(clip);

    Get.snackbar(
      '✂️ Clip Created',
      'Last ${durationSeconds}s saved as a clip',
      backgroundColor: AppColors.success,
      colorText: Colors.white,
    );

    return clip;
  }

  /// Detect highlight moments (gift spikes, viewer surges, etc.)
  List<String> _detectHighlights() {
    final highlights = <String>[];
    if (totalGifts.value > 0) highlights.add('gift_moment');
    if (likeCount.value > 100) highlights.add('like_spike');
    if (viewerCount.value > 500) highlights.add('viewer_peak');
    if (isPkMode.value) highlights.add('pk_battle');
    return highlights;
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // ---------------------------------------------------------------------------
  // Live Shopping
  // ---------------------------------------------------------------------------

  final RxList<Map<String, dynamic>> pinnedProducts =
      <Map<String, dynamic>>[].obs;
  final RxMap<String, dynamic> featuredProduct = <String, dynamic>{}.obs;

  /// Pin a product to the live stream for viewers to purchase
  void pinProduct(Map<String, dynamic> product) {
    if (!pinnedProducts.any((p) => p['id'] == product['id'])) {
      pinnedProducts.add(product);
    }
    featuredProduct.value = product;

    if (!MockService.enabled && currentLive.value != null) {
      ParseRepository.to.updateDoc('Live', currentLive.value!.id, {
        'pinnedProducts': pinnedProducts.map((p) => p).toList(),
        'featuredProductId': product['id'],
      }).catchError((_) {});
    }

    Get.snackbar(
      '🛍️ Product Pinned',
      '${product['name']} is now featured in your stream',
      backgroundColor: AppColors.success,
      colorText: Colors.white,
    );
  }

  /// Unpin a product from the live stream
  void unpinProduct(String productId) {
    pinnedProducts.removeWhere((p) => p['id'] == productId);
    if (featuredProduct['id'] == productId) {
      featuredProduct.value =
          pinnedProducts.isNotEmpty ? pinnedProducts.last : {};
    }
  }

  /// Record a product sale from the live stream
  Future<void> recordProductSale({
    required String productId,
    required String productName,
    required double price,
    required String buyerId,
  }) async {
    try {
      if (!MockService.enabled && currentLive.value != null) {
        await ParseRepository.to.addDoc('LiveSale', {
          'liveId': currentLive.value!.id,
          'hostId': currentLive.value!.hostId,
          'productId': productId,
          'productName': productName,
          'price': price,
          'buyerId': buyerId,
          'createdAt': DateTime.now().toIso8601String(),
        });
      }
      debugPrint('[LiveController] Product sale recorded: $productName');
    } catch (e) {
      debugPrint('[LiveController] recordProductSale error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Advanced Features (Sprint 2)
  // ---------------------------------------------------------------------------

  final RxBool beautyFilterEnabled = false.obs;
  final RxDouble smoothingLevel = 0.5.obs;
  final RxDouble lighteningLevel = 0.4.obs;

  Future<void> setBeautyFilter(bool enabled) async {
    if (_engine == null) return;
    beautyFilterEnabled.value = enabled;
    await _engine!.setBeautyEffectOptions(
      enabled: enabled,
      options: BeautyOptions(
        lighteningContrastLevel:
            LighteningContrastLevel.lighteningContrastNormal,
        lighteningLevel: lighteningLevel.value,
        smoothnessLevel: smoothingLevel.value,
        rednessLevel: 0.1,
      ),
    );
    debugPrint('[LiveController] Beauty filter: $enabled');
  }

  Future<void> updateBeautyParams(double smoothing, double lightening) async {
    smoothingLevel.value = smoothing;
    lighteningLevel.value = lightening;
    if (beautyFilterEnabled.value) {
      await setBeautyFilter(true);
    }
  }

  Future<void> setStreamQuality(String quality) async {
    if (_engine == null) return;
    VideoEncoderConfiguration config;
    switch (quality) {
      case 'low':
        config = const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 320, height: 240),
          frameRate: 15,
          bitrate: 200,
        );
        break;
      case 'high':
        config = const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 1280, height: 720),
          frameRate: 30,
          bitrate: 1500,
        );
        break;
      case 'medium':
      default:
        config = const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 640, height: 360),
          frameRate: 24,
          bitrate: 800,
        );
        break;
    }
    await _engine!.setVideoEncoderConfiguration(config);
    debugPrint('[LiveController] Stream quality set to $quality');
  }

  Future<String> translateComment(String text, String targetLang) async {
    if (_isMock) {
      return '[Translated to $targetLang] $text';
    }
    // In production, this would call Translation API via Firebase Function
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      return '[Translated] $text';
    } catch (e) {
      debugPrint('[LiveController] Translate error: $e');
      return text;
    }
  }

  // --------------------------------------------------------------------------
  // Mock Mode Functions
  // --------------------------------------------------------------------------

  /// Start RTMP streaming to external CDN (YouTube, Facebook, etc.)
  Future<bool> startRtmpStreaming(String rtmpUrl) async {
    if (_engine == null) return false;
    if (isRtmpStreaming.value) {
      debugPrint('[LiveController] RTMP already streaming');
      return true;
    }
    try {
      // RTMP streaming via Agora CDN push
      await _engine!.startRtmpStreamWithoutTranscoding(rtmpUrl);
      isRtmpStreaming.value = true;
      debugPrint('[LiveController] RTMP streaming started: $rtmpUrl');
      return true;
    } catch (e) {
      debugPrint('[LiveController] RTMP start error: $e');
      Get.snackbar('Error', 'Failed to start RTMP stream');
      return false;
    }
  }

  /// Stop RTMP streaming
  Future<bool> stopRtmpStreaming(String rtmpUrl) async {
    if (_engine == null) return false;
    try {
      await _engine!.stopRtmpStream(rtmpUrl);
      isRtmpStreaming.value = false;
      debugPrint('[LiveController] RTMP streaming stopped');
      return true;
    } catch (e) {
      debugPrint('[LiveController] RTMP stop error: $e');
      return false;
    }
  }

  /// Toggle screen sharing (host only)
  Future<bool> toggleScreenShare() async {
    if (_engine == null || !isHost.value) return false;
    try {
      if (isScreenSharing.value) {
        await _engine!.stopScreenCapture();
        isScreenSharing.value = false;
        debugPrint('[LiveController] Screen sharing stopped');
      } else {
        await _engine!.startScreenCapture(
          const ScreenCaptureParameters2(
            captureAudio: true,
            captureVideo: true,
          ),
        );
        isScreenSharing.value = true;
        debugPrint('[LiveController] Screen sharing started');
      }
      return true;
    } catch (e) {
      debugPrint('[LiveController] Screen share error: $e');
      Get.snackbar('Error', 'Failed to toggle screen share');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Mock Mode Functions
  // ---------------------------------------------------------------------------

  Future<bool> _startLiveMock({
    required String title,
    required LiveType type,
    String? coverImage,
    String? password,
  }) async {
    final live = await _mockService!.createLive(
      title: title,
      type: type,
      coverImage: coverImage,
      password: password,
    );

    if (live != null) {
      currentLive.value = live;
      isHost.value = true;
      isLive.value = true;
      return true;
    }
    return false;
  }

  Future<bool> _joinLiveMock(String liveId) async {
    final success = await _mockService!.joinLive(liveId);
    if (success) {
      final live = _mockService!.lives.firstWhere((l) => l.id == liveId);
      currentLive.value = live;
      isHost.value = false;
      isLive.value = true;
    }
    return success;
  }

  Future<bool> _startPkBattleMock(String opponentLiveId) async {
    isPkMode.value = true;
    pkTimeRemaining.value = 300;
    _startPkTimer();
    return true;
  }

  Future<bool> _acceptPkBattleMock(String battleId) async {
    isPkMode.value = true;
    pkTimeRemaining.value = 300;
    _startPkTimer();
    return true;
  }

  // ---------------------------------------------------------------------------
  // Pagination for Live Streams List
  // ---------------------------------------------------------------------------

  Future<void> loadLiveStreams({bool refresh = false}) async {
    if (isLoadingStreams.value) return;
    isLoadingStreams.value = true;

    try {
      if (refresh) {
        hasMoreStreams.value = true;
        liveStreamsList.clear();
      }

      if (!hasMoreStreams.value) return;

      if (MockService.enabled) {
        // Load from mock data
        final mockLives = MockData.lives;
        liveStreamsList.assignAll(mockLives);
        hasMoreStreams.value = false;
        return;
      }

      final results = await ParseRepository.to.getCollection(
        'Live',
        where: [
          ['status', '==', 'live']
        ],
        orderBy: 'viewerCount',
        descending: true,
        limit: _streamsPageSize,
        skip: liveStreamsList.length,
      );

      if (results.isEmpty) {
        hasMoreStreams.value = false;
        return;
      }

      final lives = results
          .map(
            (data) => LiveModel.fromMap(
              {...data, 'id': data['objectId']},
            ),
          )
          .toList();

      liveStreamsList.addAll(lives);
      hasMoreStreams.value = results.length >= _streamsPageSize;
    } catch (e) {
      Get.log('[LiveController] Load streams error: $e');
    } finally {
      isLoadingStreams.value = false;
    }
  }

  Future<void> refreshLives() async {
    await loadLiveStreams(refresh: true);
  }

  /// Start a real-time listener for the live streams list.
  /// Updates the list automatically when streams go live or end.
  StreamSubscription<List<Map<String, dynamic>>>? _liveListSub;

  void startRealtimeLiveList() {
    if (MockService.enabled) return;
    _liveListSub?.cancel();
    _liveListSub = ParseRepository.to
        .collectionStream(
      'Live',
      where: [
        ['status', '==', 'live']
      ],
      orderBy: 'viewerCount',
      descending: true,
      limit: 50,
    )
        .listen((results) {
      liveStreamsList.value = results
          .map((data) => LiveModel.fromMap(
                {...data, 'id': data['objectId']},
              ))
          .toList();
    }, onError: (e) => Get.log('[LiveController] live list stream error: $e'));
  }

  void stopRealtimeLiveList() {
    _liveListSub?.cancel();
    _liveListSub = null;
  }
}
