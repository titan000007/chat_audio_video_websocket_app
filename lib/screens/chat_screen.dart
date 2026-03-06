import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:lottie/lottie.dart';
import '../controllers/chat_controller.dart';
import '../widget/chat_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late VideoPlayerController _videoController;
  final ChatController controller = Get.find<ChatController>();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Chat List wala same logic: Asset video use kar rahe hain
    _videoController = VideoPlayerController.asset("assets/video/chat_screen_bg.mp4")
      ..initialize().then((_) {
        _videoController.setLooping(true);
        _videoController.setVolume(0);
        _videoController.play();
        if (mounted) {
          setState(() {
            _isInitialized = true;

          });
        }
      });
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent, // Full Transparent jaisa aapne kaha
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() => Text(
              controller.recipientName.value,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            )),
            Obx(
                  () => Text(
                controller.isConnected.value ? 'Online ✓' : 'Offline ✗',
                style: TextStyle(
                  fontSize: 12,
                  color: controller.isConnected.value
                      ? Colors.greenAccent
                      : Colors.redAccent,
                ),
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: controller.refreshMessages,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: controller.clearMessages,
          ),
        ],
      ),
      body: Stack(
        children: [
          // --- LAYER 1: ASSET VIDEO BACKGROUND ---
          SizedBox.expand(
            child: _isInitialized
                ? FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _videoController.value.size.width,
                height: _videoController.value.size.height,
                child: VideoPlayer(_videoController),
              ),
            )
                : Container(color: Colors.black), // Initial black screen
          ),

          // --- LAYER 2: DARK OVERLAY ---
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.3)),
          ),

          // --- LAYER 3: CHAT UI ---
          Column(
            children: [
              Obx(() {
                if (!controller.isConnected.value) {
                  return SafeArea(
                    bottom: false,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      color: Colors.red.withOpacity(0.8),
                      child: const Text(
                        '⚠️ Connection Lost',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),
              Expanded(
                child: Obx(() {
                  if (controller.messages.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Lottie with Error Handling
                          Lottie.network(
                            'https://lottie.host/95a3299b-0056-4b8c-851d-55e71464731a/P4u8v8N8U4.json',
                            height: 150,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.chat_bubble_outline, size: 80, color: Colors.white24);
                            },
                          ),
                          const Text(
                            'Say hi to start chatting!',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshMessages,
                    child: ListView.builder(
                      controller: controller.scrollController,
                      padding: EdgeInsets.only(
                          top: MediaQuery.of(context).padding.top + 70,
                          left: 10, right: 10, bottom: 10
                      ),
                      itemCount: controller.messages.length,
                      itemBuilder: (context, index) {
                        return MessageBubble(message: controller.messages[index]);
                      },
                    ),
                  );
                }),
              ),

              // --- INPUT AREA (Glassmorphism Effect) ---
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  border: const Border(top: BorderSide(color: Colors.white12)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller.messageController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Type message...',
                            hintStyle: const TextStyle(color: Colors.white38),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onSubmitted: (_) => controller.sendMessage(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Obx(() => CircleAvatar(
                        backgroundColor: controller.isConnected.value ? Colors.blueAccent : Colors.grey,
                        child: IconButton(
                          icon: const Icon(Icons.send, color: Colors.white, size: 20),
                          onPressed: controller.isConnected.value ? controller.sendMessage : null,
                        ),
                      )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:lottie/lottie.dart'; // Add this
// import '../controllers/chat_controller.dart';
// import '../widget/chat_bubble.dart';
//
// class ChatScreen extends GetView<ChatController> {
//   const ChatScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       // AppBar ko thoda transparent kiya hai effects dikhne ke liye
//       extendBodyBehindAppBar: false,
//       appBar: AppBar(
//         elevation: 0,
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Obx(() => Text(controller.recipientName.value)),
//             Obx(
//                   () => Text(
//                 controller.isConnected.value ? 'Online ✓' : 'Offline ✗',
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: controller.isConnected.value
//                       ? Colors.greenAccent
//                       : Colors.redAccent,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: Colors.blue.withOpacity(0.9),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: controller.refreshMessages,
//             tooltip: 'Refresh',
//           ),
//           IconButton(
//             icon: const Icon(Icons.delete_outline),
//             onPressed: controller.clearMessages,
//           ),
//         ],
//       ),
//       body: Stack(
//         children: [
//           // --- LAYER 1: LIVE ANIMATION BACKGROUND ---
//           Positioned.fill(
//             child: Lottie.asset(
//               'assets/animations/bg_chat.json', // Aapki file ka path
//               fit: BoxFit.cover,
//               repeat: true,
//             ),
//           ),
//
//           // --- LAYER 2: SOFT GRADIENT OVERLAY (For readability) ---
//           Positioned.fill(
//             child: Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Colors.white.withOpacity(0.8),
//                     Colors.white.withOpacity(0.6),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//
//           // --- LAYER 3: ORIGINAL UI ---
//           Column(
//             children: [
//               Obx(() {
//                 if (!controller.isConnected.value) {
//                   return Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(12),
//                     color: Colors.red.shade400.withOpacity(0.9),
//                     child: const Text(
//                       '⚠️ Server se connected nahi hai',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//                     ),
//                   );
//                 }
//                 return const SizedBox.shrink();
//               }),
//               Expanded(
//                 child: Obx(() {
//                   if (controller.messages.isEmpty) {
//                     return Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           // Yahan bhi ek choti animation add kar sakte hain
//                           Lottie.network(
//                             'https://assets10.lottiefiles.com/packages/lf20_dmw3t0vg.json',
//                             height: 150,
//                           ),
//                           const SizedBox(height: 20),
//                           Text(
//                             'Koi message nahi hai',
//                             style: TextStyle(
//                                 fontSize: 18,
//                                 color: Colors.blueGrey[700],
//                                 fontWeight: FontWeight.w500
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   }
//
//                   return RefreshIndicator(
//                     onRefresh: controller.refreshMessages,
//                     child: ListView.builder(
//                       controller: controller.scrollController,
//                       padding: const EdgeInsets.all(10),
//                       itemCount: controller.messages.length,
//                       itemBuilder: (context, index) {
//                         // Bubble ko wrap kiya hai animation ke liye
//                         return AnimatedOpacity(
//                           duration: const Duration(milliseconds: 300),
//                           opacity: 1.0,
//                           child: MessageBubble(message: controller.messages[index]),
//                         );
//                       },
//                     ),
//                   );
//                 }),
//               ),
//
//               // --- MESSAGE INPUT AREA ---
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.9), // Input area blur effect
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black12,
//                         blurRadius: 10,
//                         offset: Offset(0, -2),
//                       )
//                     ]
//                 ),
//                 child: SafeArea(
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: TextField(
//                           controller: controller.messageController,
//                           decoration: InputDecoration(
//                             hintText: 'Type a message...',
//                             filled: true,
//                             fillColor: Colors.grey[200],
//                             contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(30),
//                               borderSide: BorderSide.none,
//                             ),
//                           ),
//                           onSubmitted: (_) => controller.sendMessage(),
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Obx(
//                             () => FloatingActionButton(
//                           mini: true,
//                           onPressed: controller.isConnected.value
//                               ? controller.sendMessage
//                               : null,
//                           backgroundColor: controller.isConnected.value
//                               ? Colors.blue
//                               : Colors.grey,
//                           child: const Icon(Icons.send, color: Colors.white, size: 20),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }