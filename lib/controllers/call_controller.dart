import 'dart:async';
import 'package:chat_app/service/ringtone_service.dart';
import 'package:chat_app/user/web_rtc_service/webrtc_service.dart';
import 'package:get/get.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../service/socket_service.dart';

enum CallState { connecting, ringing, connected, ended }

class CallController extends GetxController {
  final int recipientId;
  final String recipientName;
  final bool isVideoCall;
  final bool isIncoming;
  final RTCSessionDescription? offer;

  final SocketService _socketService = Get.find<SocketService>();
  final WebRTCService webRTCService = Get.find<WebRTCService>();

  Rx<CallState> callState = CallState.connecting.obs;
  RxString callDuration = '00:00'.obs;

  Timer? _callTimer;
  int _seconds = 0;
  int? _callerId;
  RTCSessionDescription? _incomingOffer;
  bool _isDisposed = false;

  CallController({
    required this.recipientId,
    required this.recipientName,
    required this.isVideoCall,
    required this.isIncoming,
    this.offer,
  });

  @override
  void onInit() {
    super.onInit();
    print('🎬 CallController initialized');
    _setupWebRTCCallbacks();

    if (isIncoming) {
      if (offer != null) {
        setIncomingOffer(offer!);
      }
      callState.value = CallState.ringing;
      Get.find<RingtoneService>().playIncomingRingtone();
    } else {
      _initiateCall();
    }
  }

  void _setupWebRTCCallbacks() {
    final ringtoneService = Get.find<RingtoneService>();

    // Handle incoming call answer
    _socketService.onCallAnswered = (answer) async {
      print('✅ Call answered, setting remote description');

      ringtoneService.stopOutgoingRingtone();

      await webRTCService.setRemoteDescription(answer);
      callState.value = CallState.connected;
      _startCallTimer();
    };

    // Handle ICE candidates
    _socketService.onIceCandidate = (candidate) async {
      print('🧊 Received ICE candidate');
      await webRTCService.addIceCandidate(candidate);
    };

    // Handle call end
    _socketService.onCallEnded = () {
      print('📵 Call ended by remote');
      ringtoneService.stopAllRingtones();
      endCall(fromRemote: true);
    };

    // Handle call rejection
    _socketService.onCallRejected = () {
      print('❌ Call rejected');
      ringtoneService.stopOutgoingRingtone();
      Get.snackbar('Call Rejected', '$recipientName rejected the call');
      endCall();
    };

    // Setup peer connection ICE candidate callback
    _setupIceCandidateCallback();
  }

  void _setupIceCandidateCallback() {
    webRTCService.onIceCandidateCallback = (candidate) {
      _socketService.sendIceCandidate(
        isIncoming ? _callerId! : recipientId,
        candidate,
      );
    };
  }

  Future<void> _initiateCall() async {
    try {
      final ringtoneService = Get.find<RingtoneService>();

      // Start local media
      await webRTCService.startLocalMedia(video: isVideoCall);

      // Create peer connection
      await webRTCService.initializePeerConnection();

      // Setup ICE candidate callback
      _setupIceCandidateCallback();

      // Create offer
      final offer = await webRTCService.createOffer();

      if (offer != null) {
        // Send call initiate to server
        _socketService.initiateCall(
          recipientId,
          isVideoCall ? 'video' : 'audio',
          offer,
        );

        callState.value = CallState.ringing;

        // Play outgoing ringtone
        ringtoneService.playOutgoingRingtone();
      } else {
        Get.snackbar('Error', 'Failed to create call offer');
        Get.back();
      }
    } catch (e) {
      print('❌ Error initiating call: $e');
      Get.snackbar('Error', 'Failed to start call: $e');
      Get.back();
    }
  }

  void setIncomingOffer(RTCSessionDescription offer) {
    _incomingOffer = offer;
  }

  Future<void> acceptCall() async {
    try {
      final ringtoneService = Get.find<RingtoneService>();
      ringtoneService.stopIncomingRingtone();

      _callerId = recipientId;

      // Start local media
      await webRTCService.startLocalMedia(video: isVideoCall);

      // Create peer connection
      await webRTCService.initializePeerConnection();

      // ICE callback
      _setupIceCandidateCallback();

      // Set remote offer
      if (_incomingOffer != null) {
        await webRTCService.setRemoteDescription(_incomingOffer!);
      }

      // Create answer
      final answer = await webRTCService.createAnswer();

      if (answer != null) {
        // Send answer
        _socketService.answerCall(recipientId, answer);

        callState.value = CallState.connected;
        webRTCService.isInCall.value = true;

        _startCallTimer();
      } else {
        Get.snackbar('Error', 'Failed to answer call');
        Get.back();
      }
    } catch (e) {
      print('❌ Error accepting call: $e');
      Get.snackbar('Error', 'Failed to accept call: $e');
      Get.back();
    }
  }

  void rejectCall() {
    final ringtoneService = Get.find<RingtoneService>();
    ringtoneService.stopAllRingtones();

    _socketService.rejectCall(recipientId);
    Get.back();
  }

  void endCall({bool fromRemote = false}) {
    final ringtoneService = Get.find<RingtoneService>();
    ringtoneService.stopAllRingtones();

    if (!fromRemote) {
      _socketService.endCall(
        isIncoming ? (_callerId ?? recipientId) : recipientId,
      );
    }

    webRTCService.endCall();
    _callTimer?.cancel();
    callState.value = CallState.ended;

    Future.delayed(const Duration(seconds: 1), () {
      if (!_isDisposed) {
        Get.back();
      }
    });
  }

  void toggleMute() {
    webRTCService.toggleMute();
  }

  void toggleVideo() {
    webRTCService.toggleVideo();
  }

  void _startCallTimer() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds++;
      final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
      final seconds = (_seconds % 60).toString().padLeft(2, '0');
      callDuration.value = '$minutes:$seconds';
    });
  }

  @override
  void onClose() {
    _isDisposed = true;
    print('🧹 CallController cleanup');

    final ringtoneService = Get.find<RingtoneService>();
    ringtoneService.stopAllRingtones();

    _callTimer?.cancel();

    // ✅ CLEAR CALLBACKS
    _socketService.onCallAnswered = null;
    _socketService.onIceCandidate = null;
    _socketService.onCallEnded = null;
    _socketService.onCallRejected = null;

    super.onClose();
  }
}
