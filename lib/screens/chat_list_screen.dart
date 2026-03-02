import 'package:chat_app/controllers/chat_list_controller.dart';
import 'package:chat_app/user/model/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'chatbot_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  late VideoPlayerController _videoController;
  final ChatListController controller = Get.find<ChatListController>();

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset("assets/video/background.mp4")
      ..initialize().then((_) {
        _videoController.setLooping(true);
        _videoController.setVolume(0);
        _videoController.play();
        setState(() {});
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
      // 1. Extend body behind AppBar
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Chats', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent, // Full Transparent
        elevation: 0,
        actions: [
          Obx(
                () => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  controller.isConnected.value ? 'Online' : ' Offline',
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 2. Full Screen Video Layer
          SizedBox.expand(
            child: _videoController.value.isInitialized
                ? FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _videoController.value.size.width,
                height: _videoController.value.size.height,
                child: VideoPlayer(_videoController),
              ),
            )
                : Container(color: Colors.black),
          ),

          // 3. Dark Overlay (Taki text aur icons saaf dikhein)
          Container(color: Colors.black.withOpacity(0.2)),

          // 4. Content Layer
          Obx(() {
            if (!controller.isConnected.value) {
              return _buildEmptyState(
                Icons.cloud_off,
                'Server se connected nahi hai',
                showButton: true,
              );
            }

            if (controller.users.isEmpty) {
              return _buildEmptyState(
                Icons.people_outline,
                'Koi users online nahi hai',
              );
            }

            return ListView.builder(
              // AppBar transparent hai isliye top padding add ki hai
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 60),
              itemCount: controller.users.length,
              itemBuilder: (context, index) {
                final user = controller.users[index];
                return _buildUserCard(user);
              },
            );
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => ChatbotScreen()),
        backgroundColor: Colors.teal.withOpacity(0.8),
        child: const Icon(Icons.smart_toy, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String text, {bool showButton = false}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.white70),
          const SizedBox(height: 20),
          Text(text, style: const TextStyle(fontSize: 16, color: Colors.white)),
          if (showButton) ...[
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white24),
              onPressed: controller.reconnect,
              child: const Text('Reconnect', style: TextStyle(color: Colors.white)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUserCard(User user) {
    return Card(
      // Glassmorphism look ke liye card ko transparent kiya
      color: Colors.white.withOpacity(0.15),
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: Stack(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white24,
              radius: 28,
              child: Text(
                user.userName[0].toUpperCase(),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            if (user.isOnline)
              Positioned(
                right: 0, bottom: 0,
                child: Container(
                  width: 14, height: 14,
                  decoration: BoxDecoration(
                    color: Colors.greenAccent,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          user.userName,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
        ),
        subtitle: Text(
          user.isOnline ? 'Online' : 'Offline',
          style: TextStyle(color: user.isOnline ? Colors.greenAccent : Colors.white70, fontSize: 13),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.call, color: Colors.white70),
              onPressed: user.isOnline ? () => controller.makeAudioCall(user) : null,
            ),
            IconButton(
              icon: const Icon(Icons.videocam, color: Colors.white70),
              onPressed: user.isOnline ? () => controller.makeVideoCall(user) : null,
            ),
          ],
        ),
        onTap: () => controller.openChat(user),
      ),
    );
  }
}