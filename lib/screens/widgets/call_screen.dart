import 'package:chat_app/controllers/call_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class CallScreen extends StatelessWidget {
  final int recipientId;
  final String recipientName;
  final bool isVideoCall;
  final bool isIncoming;
  final RTCSessionDescription? offer;

  const CallScreen({
    super.key,
    required this.recipientId,
    required this.recipientName,
    required this.isVideoCall,
    required this.isIncoming,
    this.offer,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      CallController(
        recipientId: recipientId,
        recipientName: recipientName,
        isVideoCall: isVideoCall,
        isIncoming: isIncoming,
        offer: offer,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Obx(() {
          if (controller.callState.value == CallState.connecting) {
            return _buildConnectingUI(controller);
          } else if (controller.callState.value == CallState.ringing) {
            return _buildRingingUI(controller);
          } else if (controller.callState.value == CallState.connected) {
            return _buildCallUI(controller);
          } else {
            return _buildEndedUI(controller);
          }
        }),
      ),
    );
  }

  Widget _buildConnectingUI(CallController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Colors.white),
          const SizedBox(height: 30),
          Text(
            'Connecting to ${controller.recipientName}...',
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildRingingUI(CallController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.blue.shade700,
            child: Text(
              controller.recipientName[0].toUpperCase(),
              style: const TextStyle(fontSize: 50, color: Colors.white),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            controller.recipientName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isIncoming
                ? 'Incoming ${isVideoCall ? 'Video' : 'Audio'} Call...'
                : 'Calling...',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 60),
          if (isIncoming)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildCallButton(
                  icon: Icons.call_end,
                  color: Colors.red,
                  onPressed: controller.rejectCall,
                ),
                _buildCallButton(
                  icon: Icons.call,
                  color: Colors.green,
                  onPressed: controller.acceptCall,
                ),
              ],
            )
          else
            _buildCallButton(
              icon: Icons.call_end,
              color: Colors.red,
              onPressed: controller.endCall,
            ),
        ],
      ),
    );
  }

  Widget _buildCallUI(CallController controller) {
    return Stack(
      children: [
        // Remote video (full screen)
        if (isVideoCall)
          Positioned.fill(
            child: RTCVideoView(
              controller.webRTCService.remoteRenderer.value,
              objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
            ),
          )
        else
          Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.blue.shade700,
                    child: Text(
                      controller.recipientName[0].toUpperCase(),
                      style: const TextStyle(fontSize: 50, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    controller.recipientName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => Text(
                      controller.callDuration.value,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Local video (small preview for video calls)
        if (isVideoCall)
          Positioned(
            top: 40,
            right: 20,
            child: Container(
              width: 120,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Obx(
                  () => controller.webRTCService.isVideoOff.value
                      ? Container(
                          color: Colors.grey.shade800,
                          child: const Center(
                            child: Icon(
                              Icons.videocam_off,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                        )
                      : RTCVideoView(
                          controller.webRTCService.localRenderer.value,
                          mirror: true,
                          objectFit:
                              RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                        ),
                ),
              ),
            ),
          ),

        // Top info bar
        Positioned(
          top: 20,
          left: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.recipientName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Obx(
                () => Text(
                  controller.callDuration.value,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ),
            ],
          ),
        ),

        // Bottom controls
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Mute button
              Obx(
                () => _buildCallButton(
                  icon: controller.webRTCService.isMuted.value
                      ? Icons.mic_off
                      : Icons.mic,
                  color: controller.webRTCService.isMuted.value
                      ? Colors.white
                      : Colors.grey.shade800,
                  onPressed: controller.toggleMute,
                ),
              ),

              // End call button
              _buildCallButton(
                icon: Icons.call_end,
                color: Colors.red,
                size: 70,
                iconSize: 35,
                onPressed: controller.endCall,
              ),

              // Video toggle (only for video calls)
              if (isVideoCall)
                Obx(
                  () => _buildCallButton(
                    icon: controller.webRTCService.isVideoOff.value
                        ? Icons.videocam_off
                        : Icons.videocam,
                    color: controller.webRTCService.isVideoOff.value
                        ? Colors.white
                        : Colors.grey.shade800,
                    onPressed: controller.toggleVideo,
                  ),
                )
              else
                const SizedBox(width: 60),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEndedUI(CallController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.call_end, size: 80, color: Colors.red),
          const SizedBox(height: 30),
          const Text(
            'Call Ended',
            style: TextStyle(color: Colors.white, fontSize: 24),
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () => Get.back(),
            child: const Text('Back'),
          ),
        ],
      ),
    );
  }

  Widget _buildCallButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    double size = 60,
    double iconSize = 30,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: iconSize),
      ),
    );
  }
}
