import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:project_artee/main.dart';

/// Background handler (ต้องเป็น top-level function)
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  _handleMessage(message, isForeground: false);
}

/// จัดการการแจ้งเตือนทั้ง foreground และ background
Future<void> _handleMessage(
  RemoteMessage message, {
  required bool isForeground,
}) async {
  final type = message.data["type"] ?? "unknown";

  switch (type) {
    case "order":
      if (isForeground) {
        Fluttertoast.showToast(
          msg:
              "🧾 มีออเดอร์ใหม่! โต๊ะ ${message.data["tableNo"]}, Order #${message.data["orderNo"]}",
          toastLength: Toast.LENGTH_LONG,
        );
      } else {
        Fluttertoast.showToast(
          msg:
              "🧾 Order: โต๊ะ ${message.data["tableNo"]}, Order #${message.data["orderNo"]}",
          toastLength: Toast.LENGTH_LONG,
        );
      }
      detailOrderRefreshNotifier.value++;
      await FlutterRingtonePlayer().play(
        android: AndroidSounds.notification,
        ios: IosSounds.glass,
        looping: false,
        volume: 1.0,
        asAlarm: false,
      );
      break;

    case "payment":
      if (isForeground) {
        Fluttertoast.showToast(
          msg:
              "💰 มีการชำระเงิน! โต๊ะ ${message.data["tableNo"]}, Order #${message.data["orderNo"]}",
          toastLength: Toast.LENGTH_LONG,
        );
      } else {
        Fluttertoast.showToast(
          msg: "💰 Payment: Order #${message.data["orderNo"]} ถูกชำระแล้ว",
          toastLength: Toast.LENGTH_LONG,
        );
      }
      paymentRefreshNotifier.value++;
      await FlutterRingtonePlayer().play(
        android: AndroidSounds.notification,
        ios: IosSounds.electronic,
        looping: false,
        volume: 0.8,
        asAlarm: true,
      );
      break;

    case "cancel":
      // แค่ refresh DetailOrderPage, ไม่โชว์ข้อความหรือเสียง
      detailOrderRefreshNotifier.value++;
      break;

    default:
      // type อื่น ๆ
      detailOrderRefreshNotifier.value++;
      break;
  }
}

class FCMService {
  static final FirebaseMessaging messaging = FirebaseMessaging.instance;

  static Future<void> init() async {
    // Background
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Foreground
    FirebaseMessaging.onMessage.listen((message) async {
      print("📥 Foreground: ${message.notification?.title}");
      await _handleMessage(message, isForeground: true);
    });

    // เมื่อ user กด notification เปิดแอป
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final type = message.data["type"] ?? "unknown";
      final orderNo = message.data["orderNo"];
      if (type == "order") {
        Fluttertoast.showToast(
          msg: "📲 เปิดดูออเดอร์ #$orderNo",
          toastLength: Toast.LENGTH_SHORT,
        );
      } else if (type == "payment") {
        Fluttertoast.showToast(
          msg: "📲 เปิดดูการชำระเงิน #$orderNo",
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    });
  }
}
