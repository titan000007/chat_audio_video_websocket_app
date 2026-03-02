import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chat_app/service/ringtone_service.dart';
import 'package:chat_app/service/socket_service.dart';
import 'package:chat_app/controllers/call_controller.dart';
import 'package:chat_app/screens/widgets/call_screen.dart';
import 'package:video_player/video_player.dart';

class IncomingCallScreen extends StatefulWidget {
  final int callerId;
  final String callerName;
  final String callType;
  final dynamic offer;

  const IncomingCallScreen({
    super.key,
    required this.callerId,
    required this.callerName,
    required this.callType,
    required this.offer,
  });

  @override
  State<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

class _IncomingCallScreenState extends State<IncomingCallScreen> {
  late VideoPlayerController _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();

    // 1. Handle Call Ended (Agar caller call cut kar de)
    final socketService = Get.find<SocketService>();
    socketService.onCallEnded = () {
      print('IncomingCallScreen: Call ended by remote');
      Get.find<RingtoneService>().stopIncomingRingtone();
      if (mounted) {
        Get.back(); // Screen band karein
      }
    };

    // 2. Initialize Video Background
    _videoController =
        VideoPlayerController.networkUrl(
            Uri.parse(
              'https://assets.mixkit.co/videos/preview/mixkit-digital-animation-of-blue-lines-996-large.mp4',
            ),
          )
          ..initialize()
              .then((_) {
                _videoController.setLooping(true);
                _videoController.setVolume(0.0); // Mute video
                _videoController.play();
                if (mounted) {
                  setState(() {
                    _isVideoInitialized = true;
                  });
                }
              })
              .catchError((e) {
                print('Video Error: $e');
              });
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ringtoneService = Get.find<RingtoneService>();
    final socketService = Get.find<SocketService>();

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // ✅ Background Video
            if (_isVideoInitialized)
              SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _videoController.value.size.width,
                    height: _videoController.value.size.height,
                    child: VideoPlayer(_videoController),
                  ),
                ),
              )
            else
              Container(color: Colors.black),

            // ✅ Dark Overlay (Taaki text clear dikhe)
            Container(color: Colors.black.withOpacity(0.5)),

            // Content
            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),

                  // Caller Avatar
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade700,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.5),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        widget.callerName.isNotEmpty
                            ? widget.callerName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 60,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Caller Name
                  Text(
                    widget.callerName,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Call Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        widget.callType == 'video'
                            ? Icons.videocam
                            : Icons.call,
                        color: Colors.white70,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Incoming ${widget.callType == 'video' ? 'Video' : 'Audio'} Call...',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(flex: 3),

                  // Action Buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 50,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Reject Button
                        FloatingActionButton.large(
                          heroTag: 'reject_btn',
                          onPressed: () {
                            ringtoneService.stopIncomingRingtone();
                            socketService.rejectCall(widget.callerId);
                            Get.back();
                          },
                          backgroundColor: Colors.red,
                          child: const Icon(
                            Icons.call_end,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),

                        // Accept Button
                        FloatingActionButton.large(
                          heroTag: 'accept_btn',
                          onPressed: () {
                            ringtoneService.stopIncomingRingtone();

                            // Initialize Call Controller
                            final callController = Get.put(
                              CallController(
                                recipientId: widget.callerId,
                                recipientName: widget.callerName,
                                isVideoCall: widget.callType == 'video',
                                isIncoming: true,
                              ),
                            );

                            callController.setIncomingOffer(widget.offer);

                            // ✅ FIX: Auto-accept call (2 baar uthane ki problem fix)
                            callController.acceptCall();

                            // Navigate to Call Screen (Replace Incoming Screen)
                            Get.off(
                              () => CallScreen(
                                recipientId: widget.callerId,
                                recipientName: widget.callerName,
                                isVideoCall: widget.callType == 'video',
                                isIncoming: true,
                              ),
                            );
                          },
                          backgroundColor: Colors.green,
                          child: const Icon(
                            Icons.call,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Labels for buttons
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 50),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Decline',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text('Accept', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
