import 'dart:convert';
import 'package:http/http.dart' as http;

class TableService {
  static const String baseUrl =
      "https://atree-restuarant-web.vercel.app/api/staff/table";

  static Future<Map<String, dynamic>> getTables() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return {"success": true, "tables": data};
      } else {
        return {
          "success": false,
          "message": "โหลดข้อมูลโต๊ะไม่สำเร็จ (status ${response.statusCode})",
        };
      }
    } catch (e) {
      return {"success": false, "message": "Error: $e"};
    }
  }
}
