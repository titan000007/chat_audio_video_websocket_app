import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/chat_model.dart';
import '../service/socket_service.dart';

class ChatController extends GetxController {
  final SocketService _socketService = Get.find<SocketService>();
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  RxList<Message> get messages => _socketService.messages;
  RxBool get isConnected => _socketService.isConnected;

  RxInt recipientId = 2.obs;
  RxString recipientName = 'User'.obs;

  @override
  void onInit() {
    super.onInit();
    print('💡 Chat ready');
  }

  @override
  void onReady() {
    super.onReady();
    Future.delayed(const Duration(milliseconds: 300), _scrollToBottom);
  }

  @override
  void onClose() {
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void sendMessage() {
    final text = messageController.text.trim();

    if (text.isEmpty) {
      Get.snackbar(
        'Error',
        'Message type karo!',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (!isConnected.value) {
      Get.snackbar(
        'Error',
        'Server se connected nahi hai!',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    _socketService.sendMessage(text, recipientId.value);
    messageController.clear();
    _scrollToBottom();
  }

  void setRecipientId(int id) {
    recipientId.value = id;
  }

  void setUserName(String name) {
    if (name.trim().isNotEmpty) {
      _socketService.userName.value = name.trim();
      _socketService.userId.value = name.trim().hashCode;
    }
  }

  void clearMessages() {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear?'),
        content: const Text('Saare messages delete ho jayenge'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              _socketService.clearMessages();
              Get.back();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  Future<void> refreshMessages() async {
    print('🔄 Refreshing messages...');

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final loadedMessages = await _socketService.loadMessagesFromStorage();

      Get.snackbar(
        'Refreshed',
        '${loadedMessages.length} messages loaded',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 1),
      );

      _scrollToBottom();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Refresh failed: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _scrollToBottom() {
    if (!scrollController.hasClients) return;

    Future.delayed(const Duration(milliseconds: 100), () {
      if (!scrollController.hasClients) return;

      try {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } catch (e) {
        print('Scroll error: $e');
      }
    });
  }
}
