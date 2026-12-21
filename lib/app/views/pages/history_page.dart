import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/order_model.dart';
import '../../models/product_model.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/auth_controller.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final OrderController order;
  late final String buyerUid;

  @override
  void initState() {
    super.initState();
    order = Get.find<OrderController>();
    buyerUid = Get.find<AuthController>().user.value?.id ?? 'guest';

    order.loadHistory(buyerUid);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: Obx(() {
        if (order.historyLoading.value && order.history.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (order.historyError.value != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(order.historyError.value!),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => order.loadHistory(buyerUid),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }
        if (order.history.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.history, size: 48, color: Color(0xFF486078)),
                const SizedBox(height: 12),
                const Text(
                  'Belum ada pesanan.',
                  style: TextStyle(color: Color(0xFF486078)),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: order.history.length,
          itemBuilder: (_, i) {
            final o = order.history[i];
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC1E2FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.receipt,
                    color: Color(0xFF125EAD),
                    size: 20,
                  ),
                ),
                title: Text(
                  o.shopName,
                  style: const TextStyle(
                    color: Color(0xFF132C4A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      '${o.items.length} item • ${ProductModel.formatRupiah(o.total)}',
                      style: const TextStyle(
                        color: Color(0xFF486078),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      o.createdAt.toString().split('.').first,
                      style: const TextStyle(
                        color: Color(0xFF486078),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCE7F1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusLabel(o.status),
                    style: const TextStyle(
                      color: Color(0xFF132C4A),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                onTap: () => _showOrderDetail(context, o),
              ),
            );
          },
        );
      }),
    );
  }

  String _statusLabel(String status) => switch (status.toLowerCase()) {
    'siap_diambil' => 'Siap Diambil',
    'selesai' => 'Selesai',
    _ => 'Diproses',
  };

  void _showOrderDetail(BuildContext context, OrderModel order) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              order.shopName,
              style: const TextStyle(
                color: Color(0xFF132C4A),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.name} × ${item.quantity}',
                        style: const TextStyle(color: Color(0xFF486078)),
                      ),
                    ),
                    Text(
                      ProductModel.formatRupiah(item.subtotal),
                      style: const TextStyle(
                        color: Color(0xFF125EAD),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    color: Color(0xFF132C4A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  ProductModel.formatRupiah(order.total),
                  style: const TextStyle(
                    color: Color(0xFF125EAD),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
