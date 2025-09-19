import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl =
      "https://atree-restuarant-web.vercel.app/api/auth/staff";

  // Login
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
    String fcmToken,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
          "fcmToken": fcmToken,
        }),
      );

      // พยายาม decode JSON จาก response
      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        return {"success": false, "error": "Invalid server response"};
      }

      if (response.statusCode == 200 &&
          data["staff"] != null &&
          data["accessToken"] != null) {
        final prefs = await SharedPreferences.getInstance();
        print("staffID from API: ${data["staff"]["staffID"]}");
        print("fcmToken to save: $fcmToken");

        await prefs.setString("accessToken", data["accessToken"]);
        await prefs.setString("staffID", data["staff"]["staffID"].toString());
        await prefs.setString("staffName", data["staff"]["name"] ?? "");
        await prefs.setString("staffEmail", data["staff"]["email"] ?? "");
        await prefs.setString("staffRole", data["staff"]["role"] ?? "");

        // เก็บ fcmToken เฉพาะถ้ามีค่า
        if (fcmToken.isNotEmpty) {
          await prefs.setString("fcmToken", fcmToken);
        }

        return {"success": true, "data": data};
      } else {
        // ดึง error จาก response หรือ fallback เป็นข้อความทั่วไป
        final errorMessage = data["error"] ?? data["message"] ?? "Login failed";
        return {"success": false, "error": errorMessage};
      }
    } catch (e) {
      // จับข้อผิดพลาดเช่น network หรือ timeout
      return {"success": false, "error": e.toString()};
    }
  }

  // Logout
  // Logout
  static Future<Map<String, dynamic>> logout(
    String staffID,
    String fcmToken,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (staffID.isEmpty || fcmToken.isEmpty) {
        return {"success": false, "error": "No user logged in"};
      }

      final response = await http.post(
        Uri.parse("$baseUrl/logout"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"staffID": staffID, "fcmToken": fcmToken}),
      );

      final data = jsonDecode(response.body);

      print("Logout API Response: $data"); // 👈 Debug ดูค่าที่ API ส่งกลับมา

      final isSuccess =
          (data["success"] == true) ||
          (data["status"] == true) ||
          (data["message"]?.toString().toLowerCase().contains("success") ??
              false);

      if (response.statusCode == 200 && isSuccess) {
        // เก็บ fcmToken ไว้ก่อนเคลียร์
        final savedFcmToken = prefs.getString("fcmToken") ?? fcmToken;

        await prefs.clear(); // เคลียร์ข้อมูลทั้งหมด
        await prefs.setString("fcmToken", savedFcmToken); // คืนค่า fcmToken

        return {"success": true};
      } else {
        return {
          "success": false,
          "error": data["error"] ?? data["message"] ?? "Logout failed",
        };
      }
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }
}
