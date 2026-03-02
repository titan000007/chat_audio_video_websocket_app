import 'package:chat_app/service/ringtone_service.dart';
import 'package:chat_app/user/fcm_service/fcm_service.dart';
import 'package:chat_app/user/web_rtc_service/webrtc_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'controllers/chat_controller.dart';
import 'screens/welcome_screen.dart';
import 'service/socket_service.dart';
import 'service/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Correct Firebase initialization
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize Hive
  await Hive.initFlutter();
  await LocalStorageService.init();

  // Services
  Get.put(FCMService(), permanent: true);
  Get.put(WebRTCService(), permanent: true);
  Get.put(SocketService(), permanent: true);
  Get.put(RingtoneService(), permanent: true);
  Get.put(ChatController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Simple Chat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: WelcomeScreen(),
    );
  }
}
