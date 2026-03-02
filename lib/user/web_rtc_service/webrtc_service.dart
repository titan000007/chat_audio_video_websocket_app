import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:get/get.dart' hide navigator;

class WebRTCService extends GetxService {
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  Rx<RTCVideoRenderer> localRenderer = RTCVideoRenderer().obs;
  Rx<RTCVideoRenderer> remoteRenderer = RTCVideoRenderer().obs;

  RxBool isInCall = false.obs;
  RxBool isMuted = false.obs;
  RxBool isVideoOff = false.obs;

  final Map<String, dynamic> _iceServers = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
    ],
  };

  final Map<String, dynamic> _config = {
    'mandatory': {},
    'optional': [
      {'DtlsSrtpKeyAgreement': true},
    ],
  };

  @override
  void onInit() {
    super.onInit();
    _initRenderers();
  }

  Future<void> _initRenderers() async {
    await localRenderer.value.initialize();
    await remoteRenderer.value.initialize();
  }

  // Start local media (audio/video)
  Future<void> startLocalMedia({bool video = false}) async {
    try {
      final Map<String, dynamic> mediaConstraints = {
        'audio': true,
        'video': video
            ? {
                'mandatory': {
                  'minWidth': '640',
                  'minHeight': '480',
                  'minFrameRate': '30',
                },
                'facingMode': 'user',
              }
            : false,
      };

      _localStream = await navigator.mediaDevices.getUserMedia(
        mediaConstraints,
      );
      localRenderer.value.srcObject = _localStream;

      print('✅ Local media started (video: $video)');
    } catch (e) {
      print('❌ Error starting local media: $e');
      rethrow;
    }
  }

  // Create peer connection
  Function(RTCIceCandidate)? onIceCandidateCallback;

  Future<void> initializePeerConnection() async {
    try {
      // ✅ CLEANUP OLD CONNECTION FIRST
      if (_peerConnection != null) {
        print('⚠️ Cleaning up old peer connection...');
        await _peerConnection?.close();
        _peerConnection = null;
      }

      // Create new peer connection
      _peerConnection = await createPeerConnection(_iceServers, _config);

      // Add local stream tracks to peer connection
      if (_localStream != null) {
        _localStream!.getTracks().forEach((track) {
          _peerConnection!.addTrack(track, _localStream!);
        });
      }

      // Handle remote stream
      _peerConnection!.onTrack = (RTCTrackEvent event) {
        print('📡 Remote track received');
        if (event.streams.isNotEmpty) {
          _remoteStream = event.streams[0];
          remoteRenderer.value.srcObject = _remoteStream;
        }
      };

      _peerConnection!.onIceCandidate = (candidate) {
        if (candidate != null && onIceCandidateCallback != null) {
          onIceCandidateCallback!(candidate);
        }
      };

      // Handle ICE connection state
      _peerConnection!.onIceConnectionState = (state) {
        print('🔗 ICE Connection State: $state');

        if (state == RTCIceConnectionState.RTCIceConnectionStateConnected) {
          print('✅ Call connected');
          isInCall.value = true;
        }

        if (state == RTCIceConnectionState.RTCIceConnectionStateFailed) {
          print('❌ ICE connection failed');
          endCall();
        }
      };

      print('✅ Peer connection created');
    } catch (e) {
      print('❌ Error creating peer connection: $e');
      rethrow;
    }
  }

  // Create offer (caller side)
  Future<RTCSessionDescription?> createOffer() async {
    try {
      RTCSessionDescription offer = await _peerConnection!.createOffer();
      await _peerConnection!.setLocalDescription(offer);
      print('📤 Offer created');
      return offer;
    } catch (e) {
      print('❌ Error creating offer: $e');
      return null;
    }
  }

  // Create answer (receiver side)
  Future<RTCSessionDescription?> createAnswer() async {
    try {
      RTCSessionDescription answer = await _peerConnection!.createAnswer();
      await _peerConnection!.setLocalDescription(answer);
      print('📤 Answer created');
      return answer;
    } catch (e) {
      print('❌ Error creating answer: $e');
      return null;
    }
  }

  // Set remote description
  Future<void> setRemoteDescription(RTCSessionDescription description) async {
    try {
      await _peerConnection?.setRemoteDescription(description);
      print('✅ Remote description set');
    } catch (e) {
      print('❌ Error setting remote description: $e');
    }
  }

  // Add ICE candidate
  Future<void> addIceCandidate(RTCIceCandidate candidate) async {
    try {
      await _peerConnection?.addCandidate(candidate);
      print('✅ ICE candidate added');
    } catch (e) {
      print('❌ Error adding ICE candidate: $e');
    }
  }

  // Toggle mute
  void toggleMute() {
    if (_localStream != null && _localStream!.getAudioTracks().isNotEmpty) {
      bool enabled = _localStream!.getAudioTracks()[0].enabled;
      _localStream!.getAudioTracks()[0].enabled = !enabled;
      isMuted.value = !enabled;
      print('🔇 Mute toggled: ${isMuted.value}');
    }
  }

  // Toggle video
  void toggleVideo() {
    if (_localStream != null && _localStream!.getVideoTracks().isNotEmpty) {
      bool enabled = _localStream!.getVideoTracks()[0].enabled;
      _localStream!.getVideoTracks()[0].enabled = !enabled;
      isVideoOff.value = !enabled;
      print('📹 Video toggled: ${isVideoOff.value}');
    }
  }

  // IMPROVED END CALL - COMPLETE CLEANUP
  Future<void> endCall() async {
    try {
      print('🧹 Starting call cleanup...');

      // Stop all tracks first
      if (_localStream != null) {
        _localStream!.getTracks().forEach((track) {
          track.stop();
        });
        await _localStream?.dispose();
        _localStream = null;
      }

      if (_remoteStream != null) {
        _remoteStream!.getTracks().forEach((track) {
          track.stop();
        });
        await _remoteStream?.dispose();
        _remoteStream = null;
      }

      // ✅ Close peer connection
      if (_peerConnection != null) {
        await _peerConnection?.close();
        _peerConnection = null;
      }

      // ✅ Clear renderers
      localRenderer.value.srcObject = null;
      remoteRenderer.value.srcObject = null;

      // ✅ Reset states
      isInCall.value = false;
      isMuted.value = false;
      isVideoOff.value = false;

      // ✅ Clear callback
      onIceCandidateCallback = null;

      print('✅ Call cleanup complete');
    } catch (e) {
      print('❌ Error ending call: $e');
    }
  }

  @override
  void onClose() {
    endCall();
    localRenderer.value.dispose();
    remoteRenderer.value.dispose();
    super.onClose();
  }
}
