import 'package:flutter/material.dart';
import 'package:project_artee/main.dart';
import 'package:project_artee/services/confirm_payment_api.dart';
import 'package:photo_view/photo_view.dart';
import 'package:project_artee/widgets/Calculate_widget.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

// ValueNotifier<int> paymentRefreshNotifier = ValueNotifier<int>(0);

class _PaymentPageState extends State<PaymentPage> {
  late Future<List<Payment>> futurePayments;
  late VoidCallback _notifierListener;

  // เก็บสถานะ loading ของแต่ละ payment
  Map<int, bool> _isLoadingRow = {};

  @override
  void initState() {
    super.initState();
    _loadPayments();

    // สร้าง listener แยก reference
    _notifierListener = () {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _loadPayments();
      });
    };

    paymentRefreshNotifier.addListener(_notifierListener);
  }

  @override
  void dispose() {
    paymentRefreshNotifier.removeListener(_notifierListener);
    super.dispose();
  }

  void _loadPayments() {
    if (!mounted) return;
    setState(() {
      futurePayments = PaymentService.fetchPayments();
    });
  }

  void showImageDialog(String imageUrl) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            child: SizedBox(
              width: double.infinity,
              height: 400,
              child: PhotoView(
                imageProvider: NetworkImage(imageUrl),
                backgroundDecoration: const BoxDecoration(
                  color: Colors.transparent,
                ),
              ),
            ),
          ),
    );
  }

  Future<void> _confirmPromptPay(Payment p) async {
    if (!mounted) return;
    setState(() {
      _isLoadingRow[p.paymentNo] = true;
    });

    bool success = await PaymentService.confirmPayment(p.paymentNo);

    if (!mounted) return;
    setState(() {
      _isLoadingRow[p.paymentNo] = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? "ยืนยัน PromptPay เรียบร้อยแล้ว ✅"
              : "ยืนยัน PromptPay ล้มเหลว ❌",
        ),
      ),
    );

    if (success) {
      paymentRefreshNotifier.value++;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[50],
      appBar: AppBar(
        title: const Center(
          child: Text(
            "ตรวจสอบการชำระเงิน",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        centerTitle: true,
        elevation: 6,
        backgroundColor: Colors.deepOrange.shade700,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: FutureBuilder<List<Payment>>(
        future: futurePayments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("ไม่มีรายการชำระเงินรอการตรวจสอบ"));
          }

          final payments = snapshot.data!;

          return ListView(
            children:
                payments.map((p) {
                  if (p.methodName == "CASH") {
                    return CalculateWidget(
                      payment: p,
                      onSuccess: () => paymentRefreshNotifier.value++,
                      onTapImage:
                          p.image != null
                              ? () => showImageDialog(p.image!)
                              : null,
                    );
                  } else if (p.methodName == "PROMPTPAY") {
                    final isLoading = _isLoadingRow[p.paymentNo] ?? false;
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        leading:
                            p.image != null
                                ? GestureDetector(
                                  onTap: () => showImageDialog(p.image!),
                                  child: Image.network(
                                    p.image!,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  ),
                                )
                                : const Icon(
                                  Icons.receipt,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                        title: Text("Payment #${p.paymentNo} - ${p.status}"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Order No: ${p.orderNo} | Table: ${p.tableNo}",
                            ),
                            Text("Method: ${p.methodName}"),
                            Text("Total: ${p.totalCost} ฿"),
                          ],
                        ),
                        isThreeLine: true,
                        trailing:
                            isLoading
                                ? const SizedBox(
                                  width: 80,
                                  height: 36,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                                : ElevatedButton(
                                  onPressed: () => _confirmPromptPay(p),
                                  child: const Text("Confirm"),
                                ),
                      ),
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                }).toList(),
          );
        },
      ),
    );
  }
}
