import 'dart:io';
import 'package:flutter/material.dart';
import 'package:project_artee/services/genarate_qr_api.dart';
import 'package:project_artee/services/tableservice_api.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class GenerateQrPage extends StatefulWidget {
  const GenerateQrPage({super.key});

  @override
  State<GenerateQrPage> createState() => _GenerateQrPageState();
}

class _GenerateQrPageState extends State<GenerateQrPage> {
  final ScreenshotController _screenshotController = ScreenshotController();

  String _qrData = "";
  bool _loading = false;

  List<dynamic> _tables = [];
  int? _selectedTable;

  @override
  void initState() {
    super.initState();
    _loadTables(); // โหลดโต๊ะทันทีเมื่อเปิดหน้า
  }

  Future<void> _loadTables() async {
    final result = await TableService.getTables();
    print("📥 Tables API Result: $result"); // debug log

    if (!mounted) return; // ✅ ป้องกัน setState หลัง dispose

    if (result["success"]) {
      setState(() {
        _tables = result["tables"];
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result["message"])));
    }
  }

  Future<void> _createOrder() async {
    if (_selectedTable == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("กรุณาเลือกโต๊ะ")));
      return;
    }

    if (!mounted) return;
    setState(() => _loading = true);

    final result = await OrderService.generateOrder(_selectedTable!);

    if (!mounted) return; // ✅ ป้องกัน setState หลัง dispose

    setState(() => _loading = false);

    if (result["success"]) {
      if (!mounted) return;
      setState(() {
        _qrData = result["data"]["authUrl"];
      });
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result["message"])));
    }
  }

  Future<void> _saveQR() async {
    if (_qrData.isEmpty) return;
    final directory = await getApplicationDocumentsDirectory();
    final filePath = "${directory.path}/qrcode.png";

    final image = await _screenshotController.capture();
    if (image == null) return;

    final file = File(filePath);
    await file.writeAsBytes(image);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("บันทึกแล้ว: $filePath")));
  }

  Future<void> _shareQR() async {
    if (_qrData.isEmpty) return;

    final directory = await getTemporaryDirectory();
    final filePath = "${directory.path}/qrcode.png";

    final image = await _screenshotController.capture();
    if (image == null) return;

    final file = File(filePath);
    await file.writeAsBytes(image);

    if (!mounted) return;
    await Share.shareXFiles([XFile(filePath)], text: "นี่คือ QR Code 🎉");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6E5),
      body: Column(
        children: [
          // แถบสีส้ม
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            color: Colors.deepOrange,
            child: const Center(
              child: Text(
                "Generate Order QR",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          DropdownButtonFormField<int>(
                            decoration: const InputDecoration(
                              labelText: "เลือกโต๊ะ",
                              border: OutlineInputBorder(),
                            ),
                            items:
                                _tables.map<DropdownMenuItem<int>>((table) {
                                  return DropdownMenuItem<int>(
                                    value: int.tryParse(
                                      table["tableNo"].toString(),
                                    ), // parse เป็น int
                                    child: Text(
                                      "โต๊ะ ${table["locationDetail"]}",
                                    ),
                                  );
                                }).toList(),
                            value: _selectedTable,
                            onChanged: (value) {
                              setState(() {
                                _selectedTable = value;
                              });
                            },
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 24,
                              ),
                            ),
                            onPressed: _loading ? null : _createOrder,
                            icon:
                                _loading
                                    ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                    : const Icon(Icons.qr_code),
                            label: const Text("สร้าง QR"),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (_qrData.isNotEmpty)
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Screenshot(
                          controller: _screenshotController,
                          child: Container(
                            color: Colors.white,
                            child: QrImageView(
                              data: _qrData,
                              size: 220,
                              version: QrVersions.auto,
                            ),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),

                  if (_qrData.isNotEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _saveQR,
                          icon: const Icon(Icons.save),
                          label: const Text("บันทึก"),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _shareQR,
                          icon: const Icon(Icons.share),
                          label: const Text("แชร์"),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
