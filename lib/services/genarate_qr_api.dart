import 'dart:convert';
import 'package:http/http.dart' as http;

class OrderService {
  static const String baseUrl =
      "https://atree-restuarant-web.vercel.app"; // เปลี่ยนเป็น API จริง

  /// ✅ สร้าง Order และส่งกลับ QR authUrl
  static Future<Map<String, dynamic>> generateOrder(int tableNo) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/staff"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"tableNo": tableNo}),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        final table = result["tableNo"];
        final order = result["orderNo"];

        final userUrl = "https://atree-restuarant-web.vercel.app";
        final authUrl =
            "$userUrl/api/auth/customer?tableId=$table&orderId=$order";

        return {
          "success": true,
          "message": "สร้าง QR code สำเร็จ",
          "data": {"orderId": order, "authUrl": authUrl},
        };
      } else {
        final error = jsonDecode(response.body)["error"];
        return {
          "success": false,
          "message": error ?? "ไม่สามารถสร้างออร์เดอร์ได้",
        };
      }
    } catch (e) {
      return {"success": false, "message": "Error: $e"};
    }
  }

  /// ✅ ดึงรายการโต๊ะทั้งหมด
  static Future<Map<String, dynamic>> getTables() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/api/staff/table"));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {"success": true, "tables": data["tables"]};
      } else {
        return {"success": false, "message": "โหลดข้อมูลโต๊ะไม่สำเร็จ"};
      }
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }
}
