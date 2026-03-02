import 'package:chat_app/user/model/user_model.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:get/get.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../models/chat_model.dart';
import '../config/server_config.dart';
import 'local_storage_service.dart';

class SocketService extends GetxService {
  late IO.Socket socket;

  RxList<Message> messages = <Message>[].obs;
  RxList<User> activeUsers = <User>[].obs;
  RxBool isConnected = false.obs;
  RxString userName = 'User'.obs;
  RxInt userId = 0.obs;
  RxString fcmToken = ''.obs;

  final List<Map<String, dynamic>> _messageQueue = [];
  bool _isInitialized = false; // ADD THIS FLAG

  // WebRTC callbacks
  Function(
    int callerId,
    String callerName,
    String callType,
    RTCSessionDescription offer,
  )?
  onIncomingCall;
  Function(RTCSessionDescription answer)? onCallAnswered;
  Function(RTCIceCandidate candidate)? onIceCandidate;
  Function()? onCallEnded;
  Function()? onCallRejected;

  @override
  void onInit() {
    super.onInit();
    _loadMessagesFromStorage();
    // DON'T auto-connect here anymore
    // _connectToSocket(); // REMOVE THIS LINE
    print('📡 SocketService initialized (not connected yet)');
  }

  // ADD NEW METHOD: Manual connect with user info
  void connectWithUserInfo(String name, String token) {
    if (_isInitialized) {
      print('⚠️ Socket already initialized, skipping...');
      return;
    }

    // Set user info FIRST
    userName.value = name;
    userId.value = DateTime.now().millisecondsSinceEpoch + name.hashCode;
    fcmToken.value = token;

    print('🆔 User info set before connection:');
    print('   - Name: $name');
    print('   - ID: ${userId.value}');
    print('   - Token: ${token.substring(0, 20)}...');

    // NOW connect to socket
    _connectToSocket();
    _isInitialized = true;
  }

  Future<void> _loadMessagesFromStorage() async {
    try {
      final savedMessages = await LocalStorageService.getAllMessages();
      messages.addAll(savedMessages);
      print('📂 Loaded ${savedMessages.length} messages from storage');
    } catch (e) {
      print('⚠️ Error loading messages: $e');
    }
  }

  Future<List<Message>> loadMessagesFromStorage() async {
    try {
      messages.clear();
      final savedMessages = await LocalStorageService.getAllMessages();
      messages.addAll(savedMessages);
      print('🔄 Reloaded ${savedMessages.length} messages from storage');
      return savedMessages;
    } catch (e) {
      print('⚠️ Error reloading messages: $e');
      return [];
    }
  }

  void _connectToSocket() {
    print('🔌 Connecting to: ${ServerConfig.socketUrl}');
    print('📡 ${ServerConfig.displayUrl}');

    socket = IO.io(
      ServerConfig.socketUrl,
      IO.OptionBuilder()
          .setTransports([
            'websocket',
          ]) // Polling hata diya taaki connection instant ho
          .disableAutoConnect() // Keep this
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(5000)
          .setReconnectionAttempts(10)
          .build(),
    );

    _setupListeners();
    socket.connect(); // Manual connect after listeners are set
  }

  void _setupListeners() {
    socket.on('connect', (_) {
      print('✅ Socket Connected!');
      isConnected.value = true;

      // Create payload with ALREADY SET user info
      final payload = {
        'userId': userId.value,
        'userName': userName.value,
        'fcmToken': fcmToken.value,
      };

      print('📤 Sending user_join event...');
      print('📦 Payload: $payload');

      socket.emit('user_join', payload);
      print('✅ user_join event sent');

      // Send queued messages
      for (var msg in _messageQueue) {
        socket.emit('send_message', msg);
      }
      _messageQueue.clear();
    });

    socket.on('disconnect', (_) {
      print('❌ Socket Disconnected!');
      isConnected.value = false;
      Future.delayed(const Duration(seconds: 3), () {
        if (!isConnected.value) {
          print('🔄 Reconnecting...');
          socket.connect(); // Just reconnect, don't reinitialize
        }
      });
    });

    socket.on('connect_error', (error) {
      print('⚠️ Connection error: $error');
      isConnected.value = false;
    });

    // Rest of your listeners (messages, users_update, WebRTC, etc.)
    // ... keep all your existing socket.on() handlers here

    // Receive regular messages
    socket.on('receive_message', (data) {
      print('📩 Message received: $data');

      final message = Message(
        id: data['id'] ?? DateTime.now().toString(),
        text: data['text'] ?? '',
        sender: data['senderName'] ?? 'Other',
        timestamp: DateTime.now(),
        isMe: false,
      );

      messages.add(message);
      LocalStorageService.saveMessage(message);
    });

    // Users list update
    socket.on('users_update', (data) {
      print('👥 ========== USERS UPDATE ==========');
      print('📊 Raw data received: $data');
      print('📊 Data type: ${data.runtimeType}');
      print('📊 Data length: ${(data as List).length}');

      activeUsers.clear();

      for (var userJson in data) {
        print('👤 Processing user JSON: $userJson');
        final user = User.fromJson(userJson);

        print('👤 Parsed user: ${user.userName} (ID: ${user.userId})');
        print('👤 My userId: ${userId.value}');

        if (user.userId != userId.value) {
          activeUsers.add(user);
          print('✅ Added to list: ${user.userName}');
        } else {
          print('⏭️ Skipped (it\'s me): ${user.userName}');
        }
      }

      print('📊 Final active users count: ${activeUsers.length}');
      print('========================================');
    });

    // WebRTC listeners (keep all your existing ones)
    socket.on('incoming_call', (data) {
      print('📞 Incoming call from ${data['callerName']}');
      final offer = RTCSessionDescription(
        data['offer']['sdp'],
        data['offer']['type'],
      );
      if (onIncomingCall != null) {
        onIncomingCall!(
          data['callerId'],
          data['callerName'],
          data['callType'],
          offer,
        );
      }
    });

    socket.on('call_answered', (data) {
      print('✅ Call answered');
      final answer = RTCSessionDescription(
        data['answer']['sdp'],
        data['answer']['type'],
      );
      if (onCallAnswered != null) {
        onCallAnswered!(answer);
      }
    });

    socket.on('ice_candidate', (data) {
      print('🧊 ICE candidate received');
      final candidate = RTCIceCandidate(
        data['candidate']['candidate'],
        data['candidate']['sdpMid'],
        data['candidate']['sdpMLineIndex'],
      );
      if (onIceCandidate != null) {
        onIceCandidate!(candidate);
      }
    });

    socket.on('call_ended', (_) {
      print('📵 Call ended by remote');
      if (onCallEnded != null) {
        onCallEnded!();
      }
    });

    socket.on('call_rejected', (_) {
      print('❌ Call rejected');
      if (onCallRejected != null) {
        onCallRejected!();
      }
    });
  }

  // Remove old setUserInfo method, we don't need it anymore

  void sendMessage(String text, int recipientId) {
    if (text.trim().isEmpty) return;

    final messageId = DateTime.now().millisecondsSinceEpoch.toString();

    final message = Message(
      id: messageId,
      text: text.trim(),
      sender: userName.value,
      timestamp: DateTime.now(),
      isMe: true,
    );

    messages.add(message);
    LocalStorageService.saveMessage(message);

    final msgPayload = {
      'senderId': userId.value,
      'senderName': userName.value,
      'recipientId': recipientId,
      'text': text.trim(),
    };

    if (isConnected.value && socket.connected) {
      socket.emit('send_message', msgPayload);
      print('📤 Message sent: $msgPayload');
    } else {
      _messageQueue.add(msgPayload);
      print('🕒 Socket disconnected, message queued');
    }
  }

  // Keep all your WebRTC methods (initiateCall, answerCall, etc.)
  void initiateCall(
    int recipientId,
    String callType,
    RTCSessionDescription offer,
  ) {
    socket.emit('call_initiate', {
      'recipientId': recipientId,
      'callType': callType,
      'callerName': userName.value,
      'offer': {'sdp': offer.sdp, 'type': offer.type},
    });
    print('📞 Call initiated to $recipientId ($callType)');
  }

  void answerCall(int callerId, RTCSessionDescription answer) {
    socket.emit('call_answer', {
      'callerId': callerId,
      'answer': {'sdp': answer.sdp, 'type': answer.type},
    });
    print('✅ Call answered');
  }

  void sendIceCandidate(int recipientId, RTCIceCandidate candidate) {
    socket.emit('ice_candidate', {
      'recipientId': recipientId,
      'candidate': {
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      },
    });
  }

  void endCall(int recipientId) {
    socket.emit('call_end', {'recipientId': recipientId});
    print('📵 Call ended');
  }

  void rejectCall(int callerId) {
    socket.emit('call_reject', {'callerId': callerId});
    print('❌ Call rejected');
  }

  void clearMessages() {
    messages.clear();
  }

  @override
  void onClose() {
    socket.disconnect();
    socket.dispose();
    super.onClose();
  }
}
