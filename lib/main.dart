import 'dart:io';
import 'package:flutter/material.dart';
import 'package:project_artee/page/login_page.dart';
import 'package:project_artee/services/fcm_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// ไว้ในไฟล์แยกหรือบน top-level ของ main.dart
ValueNotifier<int> detailOrderRefreshNotifier = ValueNotifier<int>(0);
ValueNotifier<int> paymentRefreshNotifier = ValueNotifier<int>(0);
ValueNotifier<int> cancelRefreshNotifier = ValueNotifier<int>(0);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  if (Platform.isAndroid) {
    await _saveFcmToken();
  }

  // ✅ init FCM service
  await FCMService.init();

  runApp(const MyApp());
}

Future<void> _saveFcmToken() async {
  try {
    String? fcmToken = await FirebaseMessaging.instance.getToken();

    if (fcmToken != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcmToken', fcmToken);
      print('🔥 FCM Token saved: $fcmToken');
    }

    // Token refresh
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcmToken', newToken);
      print('♻️ Token refreshed: $newToken');
    });
  } catch (e) {
    print('❌ Error saving FCM token: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Atree kitchen',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const LoginPage(),
    );
  }
}
