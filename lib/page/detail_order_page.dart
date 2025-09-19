import 'package:flutter/material.dart';
import 'package:project_artee/main.dart';
import 'package:project_artee/services/detail_order_api.dart';

class DetailOrderPage extends StatefulWidget {
  const DetailOrderPage({super.key});

  @override
  State<DetailOrderPage> createState() => _DetailOrderPageState();
}

class _DetailOrderPageState extends State<DetailOrderPage> {
  late Future<List<DetailOrder>> futureOrders;
  String? selectedType;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    futureOrders = DetailOrderService.fetchDetailOrders();
  }

  Future<void> _acceptOrder(DetailOrder order) async {
    bool success = await DetailOrderService.updateTrack(order.detailNo, 2);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green[600],
          content: Text("✅ รับออเดอร์ ${order.detailNo} สำเร็จ"),
        ),
      );
      // Trigger refresh
      detailOrderRefreshNotifier.value++;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red[400],
          content: const Text("❌ รับออเดอร์ไม่สำเร็จ"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[50],
      appBar: AppBar(
        backgroundColor: Colors.deepOrange.shade700,
        title: const Text(
          "ออเดอร์ของลูกค้า",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 6,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: detailOrderRefreshNotifier,
        builder: (context, value, child) {
          // โหลดข้อมูลใหม่ทุกครั้งที่ notifier เปลี่ยน
          _loadOrders();

          return FutureBuilder<List<DetailOrder>>(
            future: futureOrders,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(
                  child: Text("เกิดข้อผิดพลาดโหลดออเดอร์: ${snapshot.error}"),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text("ไม่มีออเดอร์"));
              }

              final currentOrders =
                  snapshot.data!.where((o) => o.trackOrderID == 1).toList();
              final types =
                  currentOrders.map((o) => o.menuType).toSet().toList();
              final filteredOrders =
                  selectedType == null
                      ? currentOrders
                      : currentOrders
                          .where((o) => o.menuType == selectedType)
                          .toList();

              return Column(
                children: [
                  if (types.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text("เลือกประเภทอาหาร"),
                        value: selectedType,
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text("ทั้งหมด"),
                          ),
                          ...types.map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type ?? "-"),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedType = value;
                          });
                        },
                      ),
                    ),
                  Expanded(
                    child:
                        filteredOrders.isEmpty
                            ? const Center(child: Text("ไม่มีออเดอร์"))
                            : LayoutBuilder(
                              builder: (context, constraints) {
                                return SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minWidth: constraints.maxWidth,
                                    ),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.vertical,
                                      child: DataTable(
                                        headingRowColor:
                                            MaterialStateColor.resolveWith(
                                              (states) => Colors.green[200]!,
                                            ),
                                        columnSpacing: 12,
                                        dataRowHeight: 70,
                                        columns: const [
                                          DataColumn(label: Text("ลำดับ")),
                                          DataColumn(label: Text("เมนู")),
                                          DataColumn(label: Text("ประเภท")),
                                          DataColumn(label: Text("จำนวน")),
                                          DataColumn(label: Text("โต๊ะ")),
                                          DataColumn(
                                            label: Text("คำขอเพิ่มเติม"),
                                          ),
                                          DataColumn(label: Text("สถานที่")),
                                          DataColumn(label: Text("จัดการ")),
                                        ],
                                        rows:
                                            filteredOrders.asMap().entries.map((
                                              entry,
                                            ) {
                                              int index = entry.key;
                                              DetailOrder order = entry.value;
                                              return DataRow(
                                                cells: [
                                                  DataCell(
                                                    Text(
                                                      (index + 1).toString(),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        ClipRRect(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                6,
                                                              ),
                                                          child: Image.network(
                                                            order.menuImage ??
                                                                "",
                                                            width: 50,
                                                            height: 50,
                                                            fit: BoxFit.cover,
                                                            errorBuilder:
                                                                (
                                                                  context,
                                                                  error,
                                                                  stack,
                                                                ) => const Icon(
                                                                  Icons
                                                                      .fastfood,
                                                                ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 8,
                                                        ),
                                                        Flexible(
                                                          child: Text(
                                                            order.menuName ??
                                                                "",
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color:
                                                                  Colors
                                                                      .deepOrange,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  DataCell(
                                                    Text(order.menuType ?? ""),
                                                  ),
                                                  DataCell(
                                                    Text(
                                                      order.amount.toString(),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    Text(
                                                      order.tableNo.toString(),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                      width: 200,
                                                      child: Text(
                                                        order.description ?? "",
                                                        overflow:
                                                            TextOverflow
                                                                .ellipsis,
                                                        maxLines: 2,
                                                      ),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    Text(order.place ?? ""),
                                                  ),
                                                  DataCell(
                                                    ElevatedButton.icon(
                                                      icon: const Icon(
                                                        Icons.restaurant,
                                                      ),
                                                      label: const Text(
                                                        "รับออร์เดอร์",
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            const Color.fromARGB(
                                                              255,
                                                              24,
                                                              155,
                                                              76,
                                                            ),
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 12,
                                                              vertical: 8,
                                                            ),
                                                      ),
                                                      onPressed:
                                                          () => _acceptOrder(
                                                            order,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }).toList(),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
