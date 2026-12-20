import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/seller_controller.dart';
import '../../models/order_model.dart';
import '../../models/product_model.dart';
import '../../routes/app_routes.dart';
import '../widgets/list_state_view.dart';

/// Halaman daftar pesanan masuk untuk toko milik penjual.
class SellerOrdersPage extends StatelessWidget {
  const SellerOrdersPage({super.key});

  static const _ink = Color(0xFF132C4A);
  static const _muted = Color(0xFF486078);
  static const _blue = Color(0xFF125EAD);

  @override
  Widget build(BuildContext context) {
    final seller = Get.find<SellerController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan Masuk'),
        actions: [
          Obx(
            () => IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Muat ulang pesanan',
              onPressed: seller.ordersLoading.value ? null : seller.loadOrders,
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (seller.isLoading.value && seller.shop.value == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (seller.shop.value == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    size: 44,
                    color: _blue,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Buat toko terlebih dahulu untuk melihat pesanan masuk.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Get.toNamed(AppRoutes.shopEdit),
                    child: const Text('Buat toko'),
                  ),
                ],
              ),
            ),
          );
        }
        return ListStateView<OrderModel>(
          loading: seller.ordersLoading.value && seller.orders.isEmpty,
          error: seller.ordersError.value,
          onRetry: seller.loadOrders,
          items: seller.orders.toList(),
          emptyMessage: 'Belum ada pesanan masuk untuk toko Anda.',
          emptyIcon: Icons.receipt_long_outlined,
          builder: (context, orders) => RefreshIndicator(
            onRefresh: seller.loadOrders,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (_, i) {
                final o = orders[i];
                final itemQty = o.items.fold<int>(
                  0,
                  (sum, item) => sum + item.quantity,
                );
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
                        Icons.receipt_long,
                        color: _blue,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      o.items.isNotEmpty
                          ? o.items.first.name +
                                (o.items.length > 1
                                    ? ' (+${o.items.length - 1} lainnya)'
                                    : '')
                          : 'Pesanan #${o.id}',
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          '$itemQty item • ${ProductModel.formatRupiah(o.total)}',
                          style: const TextStyle(color: _muted, fontSize: 12),
                        ),
                        Text(
                          o.createdAt.toLocal().toString().split('.').first,
                          style: const TextStyle(color: _muted, fontSize: 11),
                        ),
                      ],
                    ),
                    trailing: _StatusBadge(status: o.status),
                    onTap: () => _showOrderDetail(context, seller, o),
                  ),
                );
              },
            ),
          ),
        );
      }),
    );
  }

  void _showOrderDetail(
    BuildContext context,
    SellerController seller,
    OrderModel order,
  ) {
    const statuses = [
      ('diproses', 'Diproses'),
      ('siap_diambil', 'Siap Diambil'),
      ('selesai', 'Selesai'),
    ];
    var currentStatus = order.status;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pesanan #${order.id}',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pembeli: ${order.buyerUid.isEmpty ? '-' : order.buyerUid}',
                  style: const TextStyle(color: _muted, fontSize: 12),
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
                            style: const TextStyle(color: _muted),
                          ),
                        ),
                        Text(
                          ProductModel.formatRupiah(item.subtotal),
                          style: const TextStyle(
                            color: _blue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      ProductModel.formatRupiah(order.total),
                      style: const TextStyle(
                        color: _blue,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Ubah status pesanan',
                  style: TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Wrap(
                    spacing: 8,
                    children: [
                      for (final (value, label) in statuses)
                        ChoiceChip(
                          label: Text(label),
                          selected: currentStatus == value,
                          onSelected: seller.isBusy.value
                              ? null
                              : (_) async {
                                  final ok = await seller.updateOrderStatus(
                                    order,
                                    value,
                                  );
                                  if (ok && sheetContext.mounted) {
                                    setModalState(() => currentStatus = value);
                                  }
                                },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final (bg, fg, label) = switch (normalized) {
      'selesai' => (
        const Color(0xFFDCE7F1),
        const Color(0xFF132C4A),
        'Selesai',
      ),
      'siap_diambil' => (
        const Color(0xFFC1E2FF),
        const Color(0xFF125EAD),
        'Siap Diambil',
      ),
      _ => (const Color(0xFFFFF3D6), const Color(0xFF7A4F01), 'Diproses'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
