import 'package:chat_app/screens/widgets/call_screen.dart';
import 'package:chat_app/service/ringtone_service.dart';
import 'package:chat_app/user/model/user_model.dart';
import 'package:get/get.dart';
import '../service/socket_service.dart';
import 'chat_controller.dart';
import '../screens/chat_screen.dart';
import 'call_controller.dart';
import '../screens/incoming_call_screen.dart';

class ChatListController extends GetxController {
  final SocketService _socketService = Get.find<SocketService>();

  RxList<User> get users => _socketService.activeUsers;
  RxBool get isConnected => _socketService.isConnected;

  @override
  void onInit() {
    super.onInit();
    print('💡 Chat list ready');

    // Setup incoming call handler
    _setupIncomingCallHandler();
  }

  void _setupIncomingCallHandler() {
    _socketService.onIncomingCall = (callerId, callerName, callType, offer) {
      print('📞 Handling incoming ${callType} call from $callerName');

      // ✅ GET RINGTONE SERVICE AND PLAY
      final ringtoneService = Get.find<RingtoneService>();
      ringtoneService.playIncomingRingtone();

      // Show incoming call screen
      Get.to(
        () => IncomingCallScreen(
          callerId: callerId,
          callerName: callerName,
          callType: callType,
          offer: offer,
        ),
      );
    };
  }

  // Open chat with specific user
  void openChat(User user) {
    final chatController = Get.find<ChatController>();
    chatController.setRecipientId(user.userId);
    chatController.recipientName.value = user.userName;

    Get.to(() => const ChatScreen());
  }

  // Make audio call
  void makeAudioCall(User user) async {
    print('📞 Initiating audio call to ${user.userName}');

    if (Get.isRegistered<CallController>()) {
      Get.delete<CallController>();
    }

    Get.to(
      () => CallScreen(
        recipientId: user.userId,
        recipientName: user.userName,
        isVideoCall: false,
        isIncoming: false,
      ),
    );
  }

  // Make video call
  void makeVideoCall(User user) async {
    print('📹 Initiating video call to ${user.userName}');

    // ✅ DELETE OLD CALL CONTROLLER IF EXISTS
    if (Get.isRegistered<CallController>()) {
      Get.delete<CallController>();
    }

    Get.to(
      () => CallScreen(
        recipientId: user.userId,
        recipientName: user.userName,
        isVideoCall: true,
        isIncoming: false,
      ),
    );
  }

  // Reconnect to server
  void reconnect() {
    // The socket service will auto-reconnect
    print('🔄 Reconnecting...');
  }

  @override
  void onClose() {
    // Clear the incoming call handler
    _socketService.onIncomingCall = null;
    super.onClose();
  }
}
