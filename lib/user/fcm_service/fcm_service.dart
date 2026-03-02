import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';

class FCMService extends GetxService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  RxString fcmToken = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeFCM();
  }

  Future<void> _initializeFCM() async {
    try {
      // Request permission for notifications
      NotificationSettings settings = await _firebaseMessaging
          .requestPermission(
            alert: true,
            badge: true,
            sound: true,
            provisional: false,
          );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ FCM Permission granted');

        // Get FCM token
        String? token = await _firebaseMessaging.getToken();
        if (token != null) {
          fcmToken.value = token;
          print('📱 FCM Token: $token');
        }

        // Listen for token refresh
        _firebaseMessaging.onTokenRefresh.listen((newToken) {
          fcmToken.value = newToken;
          print('🔄 FCM Token refreshed: $newToken');
        });

        // Handle foreground messages
        FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

        // Handle background messages
        FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler,
        );

        // Handle notification tap (when app is in background/terminated)
        FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
      } else {
        print('⚠️ FCM Permission denied');
      }
    } catch (e) {
      print('❌ FCM Initialization error: $e');
    }
  }

  // Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print('📨 Foreground message received');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    print('Data: ${message.data}');

    // Show local notification or handle call
    if (message.data['type'] == 'call') {
      _handleIncomingCall(message.data);
    }
  }

  // Handle notification tap
  void _handleNotificationTap(RemoteMessage message) {
    print('👆 Notification tapped');
    print('Data: ${message.data}');

    // Navigate to appropriate screen
    if (message.data['type'] == 'call') {
      // Handle call notification tap
    }
  }

  // Handle incoming call notification
  void _handleIncomingCall(Map<String, dynamic> data) {
    // This will be called when receiving a call
    // You can show a custom dialog or navigate to call screen
    Get.snackbar(
      '📞 Incoming Call',
      'From: ${data['callerName'] ?? 'Unknown'}',
      duration: const Duration(seconds: 5),
    );
  }
}

// Top-level function for background message handling
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📨 Background message received');
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
}
