import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sashlive/core/services/parse_repository.dart';

import 'package:sashlive/core/constants/agora_config.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/models/live_model.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/services/agora_token_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';

enum SeatState { empty, occupied, locked }

class SeatData {
  final String? userId;
  final String? username;
  final String? avatar;
  final int? level;
  final bool isMuted;
  final bool isSpeaking;
  final SeatState state;
  final DateTime? occupiedAt;

  SeatData({
    this.userId,
    this.username,
    this.avatar,
    this.level,
    this.isMuted = false,
    this.isSpeaking = false,
    this.state = SeatState.empty,
    this.occupiedAt,
  });

  SeatData copyWith({
    String? userId,
    String? username,
    String? avatar,
    int? level,
    bool? isMuted,
    bool? isSpeaking,
    SeatState? state,
    DateTime? occupiedAt,
  }) {
    return SeatData(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      avatar: avatar ?? this.avatar,
      level: level ?? this.level,
      isMuted: isMuted ?? this.isMuted,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      state: state ?? this.state,
      occupiedAt: occupiedAt ?? this.occupiedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'username': username,
      'avatar': avatar,
      'level': level,
      'isMuted': isMuted,
      'isSpeaking': isSpeaking,
      'state': state.name,
      'occupiedAt': occupiedAt?.toIso8601String(),
    };
  }

  factory SeatData.fromMap(Map<String, dynamic> map) {
    return SeatData(
      userId: map['userId'] as String?,
      username: map['username'] as String?,
      avatar: map['avatar'] as String?,
      level: (map['level'] as num?)?.toInt(),
      isMuted: (map['isMuted'] as bool?) ?? false,
      isSpeaking: (map['isSpeaking'] as bool?) ?? false,
      state: SeatState.values.firstWhere(
        (e) => e.name == (map['state'] as String?),
        orElse: () => SeatState.empty,
      ),
      occupiedAt:
          map['occupiedAt'] != null ? DateTime.parse(map['occupiedAt'] as String) : null,
    );
  }
}

class MicQueueRequest {
  final String userId;
  final String username;
  final String avatar;
  final DateTime requestedAt;

  MicQueueRequest({
    required this.userId,
    required this.username,
    required this.avatar,
    required this.requestedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'username': username,
      'avatar': avatar,
      'requestedAt': requestedAt.toIso8601String(),
    };
  }

  factory MicQueueRequest.fromMap(Map<String, dynamic> map) {
    return MicQueueRequest(
      userId: map['userId'] as String? ?? '',
      username: map['username'] as String? ?? '',
      avatar: map['avatar'] as String? ?? '',
      requestedAt: DateTime.parse(map['requestedAt'] as String? ?? DateTime.now().toIso8601String()),
    );
  }
}

class VoiceChatController extends GetxController {
  // Dependencies
  final AuthController _authController = Get.find<AuthController>();

  // Agora RTC Engine
  RtcEngine? _engine;

  // Room state
  final Rx<LiveModel?> currentRoom = Rx<LiveModel?>(null);
  final RxBool isJoined = false.obs;
  final RxBool isHost = false.obs;
  final RxBool isLoading = false.obs;
  final RxInt audienceCount = 0.obs;

  // Seat management (max 9 seats)
  static const int maxSeats = 9;
  final RxList<SeatData> seats = <SeatData>[].obs;
  final RxList<MicQueueRequest> micQueue = <MicQueueRequest>[].obs;
  final RxInt mySeatIndex = (-1).obs; // -1 = not seated

  // Audio state
  final RxBool isMuted = false.obs;
  final RxBool isSpeakerOn = true.obs;
  final RxMap<int, int> audioLevels = <int, int>{}.obs; // uid -> level

  // Audio effects
  final RxInt voiceChangerPreset = 0.obs; // 0 = off
  final RxInt reverbPreset = 0.obs; // 0 = off
  final RxBool noiseSuppressionEnabled = true.obs;

  // Parse listeners
  StreamSubscription<Map<String, dynamic>?>? _roomListener;
  StreamSubscription<List<Map<String, dynamic>>>? _seatsListener;

  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    _initializeSeats();
  }

  @override
  void onClose() {
    leaveRoom();
    _roomListener?.cancel();
    _seatsListener?.cancel();
    _engine?.release();
    super.onClose();
  }

  void _initializeSeats() {
    seats.value = List.generate(
      maxSeats,
      (index) => SeatData(state: SeatState.empty),
    );
  }

  // ─── Room Lifecycle ────────────────────────────────────────────────────────

  /// Create a new voice chat room
  Future<LiveModel?> createRoom({
    required String title,
    String? description,
    String? themeId,
  }) async {
    try {
      isLoading.value = true;

      final user = _authController.currentUser.value;
      if (user == null) {
        Get.snackbar('Error', 'You must be logged in to create a room',
            backgroundColor: AppColors.error,);
        return null;
      }

      // Request microphone permission
      final micPermission = await Permission.microphone.request();
      if (!micPermission.isGranted) {
        Get.snackbar('Permission Denied', 'Microphone permission is required',
            backgroundColor: AppColors.error,);
        return null;
      }

      final roomId = 'voice_${DateTime.now().millisecondsSinceEpoch}';
      final channelName = AgoraConfig.channelForAudioRoom(roomId);

      // Fetch Agora token
      final token = await Get.find<AgoraTokenService>().generatePublisherToken(
        channelName: channelName,
        uid: int.parse(user.uid.hashCode.abs().toString().substring(0, 8)),
      );

      if (_isMock) {
        // Mock mode: create room without Firestore
        final room = LiveModel(
          id: roomId,
          hostId: user.uid,
          hostName: user.displayName,
          hostAvatar: user.avatar,
          title: title,
          type: LiveType.audioRoom,
          status: LiveStatus.live,
          agoraChannel: channelName,
          agoraToken: token?['token'] as String?,
          maxSeats: maxSeats,
          seats: [],
          startedAt: DateTime.now(),
        );

        currentRoom.value = room;
        isHost.value = true;

        // Initialize Agora and join channel
        await _initializeAgora();
        await _joinChannel(channelName, token?['token'] as String?, user.uid);

        // Host occupies seat 0
        _occupySeat(0, user);

        Get.snackbar('Room Created', 'Your voice chat room is now live!',
            backgroundColor: AppColors.success,);

        return room;
      } else {
        // Parse mode: create Parse document
        final roomData = {
          'hostId': user.uid,
          'hostName': user.displayName,
          'hostAvatar': user.avatar,
          'title': title,
          'type': LiveType.audioRoom.name,
          'status': LiveStatus.live.name,
          'agoraChannel': channelName,
          'agoraToken': token?['token'] as String?,
          'maxSeats': maxSeats,
          'viewerCount': 0,
          'startedAt': DateTime.now().toIso8601String(),
          'seats': seats.map((s) => s.toMap()).toList(),
        };

        final roomObjectId = await ParseRepository.to.addDoc('Live', roomData);
        if (roomObjectId == null) throw Exception('Failed to create room in Parse');

        final room = LiveModel.fromMap(roomData..addAll({'id': roomObjectId}));
        currentRoom.value = room;
        isHost.value = true;

        // Initialize Agora and join channel
        await _initializeAgora();
        await _joinChannel(channelName, token?['token'] as String?, user.uid);

        // Host occupies seat 0
        _occupySeat(0, user);
        await _syncSeatsToParse();

        // Listen for updates
        _listenToRoomUpdates(roomObjectId);

        Get.snackbar('Room Created', 'Your voice chat room is now live!',
            backgroundColor: AppColors.success,);

        return room;
      }
    } catch (e) {
      debugPrint('Error creating room: $e');
      Get.snackbar('Error', 'Failed to create room: $e',
          backgroundColor: AppColors.error,);
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Join an existing voice chat room as audience
  Future<bool> joinRoom(LiveModel room) async {
    try {
      isLoading.value = true;

      final user = _authController.currentUser.value;
      if (user == null) {
        Get.snackbar('Error', 'You must be logged in to join a room',
            backgroundColor: AppColors.error,);
        return false;
      }

      // Request microphone permission (for potential seat request)
      await Permission.microphone.request();

      currentRoom.value = room;
      isHost.value = room.hostId == user.uid;

      // Initialize Agora and join channel in audience mode
      await _initializeAgora();
      await _joinChannel(room.agoraChannel, room.agoraToken, user.uid,
          asAudience: true,);

      if (!_isMock) {
        // Listen to room updates
        _listenToRoomUpdates(room.id);

        // Increment viewer count
        final obj = ParseObject('Live')..objectId = room.id;
        obj.setIncrement('viewerCount', 1);
        await obj.save();
      }

      Get.snackbar('Joined Room', 'You are now in ${room.title}',
          backgroundColor: AppColors.success,);

      return true;
    } catch (e) {
      debugPrint('Error joining room: $e');
      Get.snackbar('Error', 'Failed to join room: $e',
          backgroundColor: AppColors.error,);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Leave the current voice chat room
  Future<void> leaveRoom() async {
    try {
      if (currentRoom.value == null) return;

      final roomId = currentRoom.value!.id;

      // Leave seat if occupied
      if (mySeatIndex.value >= 0) {
        await leaveSeat();
      }

      // Leave Agora channel
      await _engine?.leaveChannel();
      isJoined.value = false;

      if (!_isMock) {
        // Decrement viewer count
        final obj = ParseObject('Live')..objectId = roomId;
        obj.setIncrement('viewerCount', -1);
        await obj.save();

        // If host is leaving, transfer host or close room
        if (isHost.value) {
          await _handleHostLeave(roomId);
        }
      }

      // Clean up
      _roomListener?.cancel();
      _seatsListener?.cancel();
      currentRoom.value = null;
      isHost.value = false;
      mySeatIndex.value = -1;
      _initializeSeats();
      micQueue.clear();
    } catch (e) {
      debugPrint('Error leaving room: $e');
    }
  }

  /// Handle host leaving: transfer to longest-seated occupant or close room
  Future<void> _handleHostLeave(String roomId) async {
    if (_isMock) return;
    // Production: update Firestore
    // Find longest-seated occupant (excluding host at seat 0)
    SeatData? longestSeated;
    int longestSeatIndex = -1;

    for (int i = 1; i < seats.length; i++) {
      final seat = seats[i];
      if (seat.state == SeatState.occupied && seat.occupiedAt != null) {
        if (longestSeated == null ||
            seat.occupiedAt!.isBefore(longestSeated.occupiedAt!)) {
          longestSeated = seat;
          longestSeatIndex = i;
        }
      }
    }

    if (longestSeated != null && longestSeatIndex >= 0) {
      await ParseRepository.to.updateDoc('Live', roomId, {
        'hostId': longestSeated.userId,
        'hostName': longestSeated.username,
        'hostAvatar': longestSeated.avatar,
      });
      Get.snackbar(
        'Host Transferred',
        '${longestSeated.username} is now the host',
        backgroundColor: AppColors.primary,
      );
    } else {
      await ParseRepository.to.updateDoc('Live', roomId, {
        'status': LiveStatus.ended.name,
        'endedAt': DateTime.now().toIso8601String(),
      });
      Get.snackbar('Room Closed', 'The room has been closed',
          backgroundColor: AppColors.grey,);
    }
  }

  // ─── Agora Initialization ──────────────────────────────────────────────────

  Future<void> _initializeAgora() async {
    if (_engine != null) return;

    _engine = createAgoraRtcEngine();
    await _engine!.initialize(const RtcEngineContext(
      appId: AgoraConfig.appId,
      channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
    ),);

    // Register event handlers
    _engine!.registerEventHandler(RtcEngineEventHandler(
      onJoinChannelSuccess: (connection, elapsed) {
        debugPrint('Joined channel: ${connection.channelId}');
        isJoined.value = true;
      },
      onUserJoined: (connection, remoteUid, elapsed) {
        debugPrint('User joined: $remoteUid');
        audienceCount.value++;
      },
      onUserOffline: (connection, remoteUid, reason) {
        debugPrint('User offline: $remoteUid');
        audienceCount.value--;
      },
      onAudioVolumeIndication:
          (connection, speakers, speakerNumber, totalVolume) {
        for (var speaker in speakers) {
          audioLevels[speaker.uid!] = speaker.volume!;
          _updateSeatSpeakingState(speaker.uid!, speaker.volume! > 10);
        }
      },
      onError: (err, msg) {
        debugPrint('Agora error: $err - $msg');
      },
    ),);

    // Enable audio volume indication
    await _engine!.enableAudioVolumeIndication(
      interval: 200,
      smooth: 3,
      reportVad: true,
    );

    // Enable noise suppression by default
    await _engine!.setAudioProfile(
      profile: AudioProfileType.audioProfileMusicHighQuality,
      scenario: AudioScenarioType.audioScenarioGameStreaming,
    );
  }

  Future<void> _joinChannel(
    String channelName,
    String? token,
    String userId, {
    bool asAudience = false,
  }) async {
    if (_engine == null) return;

    // Set client role
    await _engine!.setClientRole(
      role: asAudience
          ? ClientRoleType.clientRoleAudience
          : ClientRoleType.clientRoleBroadcaster,
    );

    // Join channel
    final uid = int.parse(userId.hashCode.toString().substring(0, 8));
    await _engine!.joinChannel(
      token: token ?? '',
      channelId: channelName,
      uid: uid,
      options: const ChannelMediaOptions(
        autoSubscribeAudio: true,
        publishMicrophoneTrack: true,
      ),
    );
  }

  // ─── Seat Management ───────────────────────────────────────────────────────

  /// Request a seat (adds to mic queue)
  Future<void> requestSeat() async {
    final user = _authController.currentUser.value;
    if (user == null) return;

    // Check if already in queue
    if (micQueue.any((req) => req.userId == user.uid)) {
      Get.snackbar('Already Requested', 'You are already in the mic queue',
          backgroundColor: AppColors.grey,);
      return;
    }

    // Check if already seated
    if (mySeatIndex.value >= 0) {
      Get.snackbar('Already Seated', 'You are already on a seat',
          backgroundColor: AppColors.grey,);
      return;
    }

    final request = MicQueueRequest(
      userId: user.uid,
      username: user.displayName,
      avatar: user.avatar,
      requestedAt: DateTime.now(),
    );

    micQueue.add(request);

    if (!_isMock) {
      // Production: add to Parse mic queue
      await ParseRepository.to.addDoc('MicQueueRequest', {
        'liveId': currentRoom.value!.id,
        ...request.toMap(),
      });
    }

    Get.snackbar('Request Sent', 'Your seat request has been sent to the host',
        backgroundColor: AppColors.success,);
  }

  /// Approve a seat request (host only)
  Future<void> approveSeatRequest(
      MicQueueRequest request, int seatIndex,) async {
    if (!isHost.value) return;

    // Validate seat index
    if (seatIndex < 0 || seatIndex >= maxSeats) {
      Get.snackbar('Invalid Seat', 'Seat index out of range',
          backgroundColor: AppColors.error,);
      return;
    }

    final seat = seats[seatIndex];

    // Check seat state
    if (seat.state == SeatState.locked) {
      Get.snackbar('Seat Locked', 'This seat is locked',
          backgroundColor: AppColors.error,);
      return;
    }

    if (seat.state == SeatState.occupied) {
      Get.snackbar('Seat Occupied', 'This seat is already occupied',
          backgroundColor: AppColors.error,);
      return;
    }

    // Check for duplicate user (Property 9: Seat Exclusivity)
    if (_isUserAlreadySeated(request.userId)) {
      Get.snackbar('Already Seated', 'This user is already on another seat',
          backgroundColor: AppColors.error,);
      return;
    }

    // Occupy seat
    final user = UserModel(
      uid: request.userId,
      displayName: request.username,
      avatar: request.avatar,
      username: request.username,
      createdAt: DateTime.now(),
    );

    _occupySeat(seatIndex, user);

    // Remove from queue
    micQueue.removeWhere((req) => req.userId == request.userId);

    if (!_isMock) {
      await _syncSeatsToParse();
      await _removeMicQueueEntry(request.userId);
    }

    Get.snackbar('Seat Approved', '${request.username} has been seated',
        backgroundColor: AppColors.success,);
  }

  /// Reject a seat request (host only)
  Future<void> rejectSeatRequest(MicQueueRequest request) async {
    if (!isHost.value) return;

    micQueue.removeWhere((req) => req.userId == request.userId);

    if (!_isMock) {
      await _removeMicQueueEntry(request.userId);
    }

    Get.snackbar(
        'Request Rejected', '${request.username}\'s request was rejected',
        backgroundColor: AppColors.grey,);
  }

  /// Occupy a seat
  void _occupySeat(int seatIndex, UserModel user) {
    seats[seatIndex] = SeatData(
      userId: user.uid,
      username: user.displayName,
      avatar: user.avatar,
      level: user.level,
      state: SeatState.occupied,
      occupiedAt: DateTime.now(),
      isMuted: false,
      isSpeaking: false,
    );

    // If it's the current user, update mySeatIndex and switch to broadcaster
    if (user.uid == _authController.currentUser.value?.uid) {
      mySeatIndex.value = seatIndex;
      _engine?.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    }
  }

  /// Leave seat
  Future<void> leaveSeat() async {
    if (mySeatIndex.value < 0) return;

    final seatIndex = mySeatIndex.value;

    // Clear seat
    seats[seatIndex] = SeatData(state: SeatState.empty);
    mySeatIndex.value = -1;

    // Switch back to audience mode
    await _engine?.setClientRole(role: ClientRoleType.clientRoleAudience);

    if (!_isMock) {
      await _syncSeatsToParse();
    }

    Get.snackbar('Left Seat', 'You have left the seat',
        backgroundColor: AppColors.grey,);
  }

  /// Kick a user from seat (host only)
  Future<void> kickFromSeat(int seatIndex) async {
    if (!isHost.value) return;

    if (seatIndex < 0 || seatIndex >= maxSeats) return;

    final seat = seats[seatIndex];
    if (seat.state != SeatState.occupied) return;

    final username = seat.username;

    // Clear seat
    seats[seatIndex] = SeatData(state: SeatState.empty);

    if (!_isMock) {
      await _syncSeatsToParse();
    }

    Get.snackbar('User Kicked', '$username has been kicked from the seat',
        backgroundColor: AppColors.error,);
  }

  /// Mute/unmute a seat (host only)
  Future<void> toggleSeatMute(int seatIndex) async {
    if (!isHost.value) return;

    if (seatIndex < 0 || seatIndex >= maxSeats) return;

    final seat = seats[seatIndex];
    if (seat.state != SeatState.occupied) return;

    seats[seatIndex] = seat.copyWith(isMuted: !seat.isMuted);

    if (!_isMock) {
      await _syncSeatsToParse();
    }
  }

  /// Lock/unlock a seat (host only)
  Future<void> toggleSeatLock(int seatIndex) async {
    if (!isHost.value) return;

    if (seatIndex < 0 || seatIndex >= maxSeats) return;

    final seat = seats[seatIndex];

    if (seat.state == SeatState.locked) {
      seats[seatIndex] = SeatData(state: SeatState.empty);
    } else if (seat.state == SeatState.empty) {
      seats[seatIndex] = SeatData(state: SeatState.locked);
    }

    if (!_isMock) {
      await _syncSeatsToParse();
    }
  }

  /// Check if user is already seated (Property 9: Seat Exclusivity)
  bool _isUserAlreadySeated(String userId) {
    return seats.any(
        (seat) => seat.state == SeatState.occupied && seat.userId == userId,);
  }

  /// Update seat speaking state based on audio level
  void _updateSeatSpeakingState(int uid, bool isSpeaking) {
    for (int i = 0; i < seats.length; i++) {
      final seat = seats[i];
      if (seat.state == SeatState.occupied && seat.userId != null) {
        final seatUid =
            int.parse(seat.userId!.hashCode.toString().substring(0, 8));
        if (seatUid == uid) {
          seats[i] = seat.copyWith(isSpeaking: isSpeaking);
          break;
        }
      }
    }
  }

  /// Sync seats to Parse
  Future<void> _syncSeatsToParse() async {
    if (_isMock || currentRoom.value == null) return;
    
    final seatsData = seats.map((seat) => seat.toMap()).toList();
    await ParseRepository.to.updateDoc('Live', currentRoom.value!.id, {'seats': seatsData});
  }

  /// Remove mic queue entry from Parse
  Future<void> _removeMicQueueEntry(String userId) async {
    if (_isMock || currentRoom.value == null) return;
    
    // We need to find the MicQueueRequest objectId for this user in this room
    final query = QueryBuilder<ParseObject>(ParseObject('MicQueueRequest'))
      ..whereEqualTo('liveId', currentRoom.value!.id)
      ..whereEqualTo('userId', userId);
    final response = await query.query();
    if (response.success && response.results != null && response.results!.isNotEmpty) {
      final obj = response.results!.first as ParseObject;
      await obj.delete();
    }
  }

  // ─── Audio Controls ────────────────────────────────────────────────────────

  /// Toggle microphone mute
  Future<void> toggleMute() async {
    isMuted.value = !isMuted.value;
    await _engine?.muteLocalAudioStream(isMuted.value);

    // Update seat state
    if (mySeatIndex.value >= 0) {
      seats[mySeatIndex.value] =
          seats[mySeatIndex.value].copyWith(isMuted: isMuted.value);
      if (!_isMock) {
        await _syncSeatsToParse();
      }
    }
  }

  /// Toggle speaker
  Future<void> toggleSpeaker() async {
    isSpeakerOn.value = !isSpeakerOn.value;
    await _engine?.setEnableSpeakerphone(isSpeakerOn.value);
  }

  // ─── Audio Effects ─────────────────────────────────────────────────────────

  /// Apply voice changer effect
  Future<void> applyVoiceChanger(int preset) async {
    voiceChangerPreset.value = preset;

    if (preset == 0) {
      // Off
      await _engine
          ?.setVoiceBeautifierPreset(VoiceBeautifierPreset.voiceBeautifierOff);
    } else if (preset == 1) {
      // Male to female
      await _engine
          ?.setVoiceConversionPreset(VoiceConversionPreset.voiceChangerNeutral);
    } else if (preset == 2) {
      // Female to male
      await _engine
          ?.setVoiceConversionPreset(VoiceConversionPreset.voiceChangerSweet);
    } else if (preset == 3) {
      // Chipmunk
      await _engine?.setLocalVoicePitch(1.5);
    } else if (preset == 4) {
      // Deep voice
      await _engine?.setLocalVoicePitch(0.7);
    }
  }

  /// Apply reverb effect
  Future<void> applyReverb(int preset) async {
    reverbPreset.value = preset;

    if (preset == 0) {
      // Off
      await _engine?.setAudioEffectPreset(AudioEffectPreset.audioEffectOff);
    } else if (preset == 1) {
      // KTV
      await _engine?.setAudioEffectPreset(AudioEffectPreset.roomAcousticsKtv);
    } else if (preset == 2) {
      // Concert Hall
      await _engine
          ?.setAudioEffectPreset(AudioEffectPreset.roomAcousticsVocalConcert);
    } else if (preset == 3) {
      // Studio
      await _engine
          ?.setAudioEffectPreset(AudioEffectPreset.roomAcousticsStudio);
    } else if (preset == 4) {
      // Phonograph
      await _engine
          ?.setAudioEffectPreset(AudioEffectPreset.roomAcousticsPhonograph);
    }
  }

  /// Toggle noise suppression
  Future<void> toggleNoiseSuppression() async {
    noiseSuppressionEnabled.value = !noiseSuppressionEnabled.value;

    await _engine?.setAudioProfile(
      profile: AudioProfileType.audioProfileMusicHighQuality,
      scenario: noiseSuppressionEnabled.value
          ? AudioScenarioType.audioScenarioGameStreaming
          : AudioScenarioType.audioScenarioDefault,
    );
  }

  // ─── Firestore Listeners ───────────────────────────────────────────────────

  void _listenToRoomUpdates(String roomId) {
    if (_isMock) return;

    _roomListener = ParseRepository.to.docStream('Live', roomId).listen((data) {
      if (data == null) return;
      final room = LiveModel.fromMap({...data, 'id': roomId});
      currentRoom.value = room;
      audienceCount.value = room.viewerCount;
      if (data['seats'] != null) {
        final seatsData = List<Map<String, dynamic>>.from(data['seats']);
        seats.value = seatsData.map((s) => SeatData.fromMap(s)).toList();
      }
    });

    _seatsListener = ParseRepository.to
        .collectionStream('MicQueueRequest', where: [['liveId', '==', roomId]])
        .listen((snapshot) {
      micQueue.value = snapshot
          .map((data) => MicQueueRequest.fromMap(data))
          .toList();
    });
  }
}

