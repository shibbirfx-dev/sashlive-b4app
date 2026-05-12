import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as webrtc;
import 'package:get/get.dart';
import '../mock/mock_service.dart';

/// WebRTC Fallback Service
/// Provides WebRTC-based video/audio streaming as a fallback when Agora is unavailable
/// or in regions where Agora is blocked.
class WebRTCService extends GetxService {
  webrtc.RTCPeerConnection? _peerConnection;
  webrtc.MediaStream? _localStream;
  webrtc.MediaStream? _remoteStream;

  final _iceServers = [
    {
      'urls': [
        'stun:stun1.l.google.com:19302',
        'stun:stun2.l.google.com:19302',
      ],
    },
  ];

  final _remoteStreamCtrl = StreamController<webrtc.MediaStream?>.broadcast();
  Stream<webrtc.MediaStream?> get onRemoteStream => _remoteStreamCtrl.stream;

  final RxBool isConnected = false.obs;
  final RxBool isConnecting = false.obs;
  final RxString connectionState = 'new'.obs;

  Future<bool> initialize({
    required String roomId,
    required bool isHost,
  }) async {
    if (MockService.enabled) {
      isConnected.value = true;
      Get.log('[WebRTC] Initialized (mock mode)');
      return true;
    }

    try {
      isConnecting.value = true;

      // Create peer connection
      _peerConnection = await webrtc.createPeerConnection({
        'iceServers': _iceServers,
        'sdpSemantics': 'unified-plan',
      });

      // Get local media stream
      _localStream = await webrtc.navigator.mediaDevices.getUserMedia({
        'video':
            isHost ? {'width': 1280, 'height': 720, 'frameRate': 30} : true,
        'audio': true,
      });

      // Add local stream tracks to peer connection
      for (final track in _localStream!.getTracks()) {
        await _peerConnection!.addTrack(track, _localStream!);
      }

      // Handle remote stream
      _peerConnection!.onTrack = (webrtc.RTCTrackEvent event) {
        if (event.streams.isNotEmpty) {
          _remoteStream = event.streams[0];
          _remoteStreamCtrl.add(_remoteStream);
          isConnected.value = true;
          connectionState.value = 'connected';
        }
      };

      // Handle ICE candidates
      _peerConnection!.onIceCandidate = (candidate) {
        Get.log('[WebRTC] ICE candidate: ${candidate.toMap()}');
      };

      // Handle connection state changes
      _peerConnection!.onConnectionState = (state) {
        connectionState.value = state.toString();
        isConnected.value = state ==
            webrtc.RTCPeerConnectionState.RTCPeerConnectionStateConnected;
        Get.log('[WebRTC] Connection state: $state');
      };

      isConnecting.value = false;
      Get.log('[WebRTC] Initialized successfully');
      return true;
    } catch (e) {
      isConnecting.value = false;
      debugPrint('[WebRTC] Init error: $e');
      return false;
    }
  }

  Future<String?> createOffer() async {
    if (_peerConnection == null) return null;
    try {
      final offer = await _peerConnection!.createOffer();
      await _peerConnection!.setLocalDescription(offer);
      return offer.sdp;
    } catch (e) {
      debugPrint('[WebRTC] Create offer error: $e');
      return null;
    }
  }

  Future<void> handleAnswer(String answerSdp) async {
    if (_peerConnection == null) return;
    try {
      final answer = webrtc.RTCSessionDescription(answerSdp, 'answer');
      await _peerConnection!.setRemoteDescription(answer);
    } catch (e) {
      debugPrint('[WebRTC] Handle answer error: $e');
    }
  }

  Future<void> addIceCandidate(Map<String, dynamic> candidate) async {
    if (_peerConnection == null) return;
    try {
      final iceCandidate = webrtc.RTCIceCandidate(
        candidate['candidate'] as String,
        candidate['sdpMid'] as String?,
        candidate['sdpMlineIndex'] as int?,
      );
      await _peerConnection!.addCandidate(iceCandidate);
    } catch (e) {
      debugPrint('[WebRTC] Add ICE candidate error: $e');
    }
  }

  webrtc.MediaStream? get localStream => _localStream;
  webrtc.MediaStream? get remoteStream => _remoteStream;

  Future<void> toggleAudio(bool enabled) async {
    final audioTrack = _localStream?.getAudioTracks().firstOrNull;
    if (audioTrack != null) audioTrack.enabled = enabled;
  }

  Future<void> toggleVideo(bool enabled) async {
    final videoTrack = _localStream?.getVideoTracks().firstOrNull;
    if (videoTrack != null) videoTrack.enabled = enabled;
  }

  Future<void> switchCamera() async {
    final videoTrack = _localStream?.getVideoTracks().firstOrNull;
    if (videoTrack != null) {
      await webrtc.Helper.switchCamera(videoTrack);
    }
  }

  @override
  void onClose() {
    _remoteStreamCtrl.close();
    _localStream?.getTracks().forEach((track) => track.stop());
    _localStream?.dispose();
    _peerConnection?.close();
    super.onClose();
  }
}
