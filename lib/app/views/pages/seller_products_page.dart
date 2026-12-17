import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../models/product_model.dart';
import '../../controllers/seller_controller.dart';
import '../widgets/list_state_view.dart';

class SellerProductsPage extends StatelessWidget {
  const SellerProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final seller = Get.find<SellerController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produk Saya'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Tambah produk',
            onPressed: () => Get.toNamed(
              seller.shop.value == null
                  ? AppRoutes.shopEdit
                  : AppRoutes.productEdit,
            ),
          ),
        ],
      ),
      body: Obx(
        () => ListStateView(
          loading: seller.isLoading.value,
          error: seller.error.value,
          onRetry: seller.load,
          items: seller.products,
          emptyMessage: 'Belum ada produk. Tambahkan yang pertama.',
          emptyIcon: Icons.inventory_2_outlined,
          builder: (context, products) => ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: products.length,
            itemBuilder: (_, i) {
              final p = products[i];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: const TextStyle(
                            color: Color(0xFF132C4A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (!p.isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE0E0),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Nonaktif',
                            style: TextStyle(
                              color: Color(0xFFB00020),
                              fontSize: 11,
                            ),
                          ),
                        ),
                    ],
                  ),
                  subtitle: Text(
                    '${ProductModel.formatRupiah(p.price)} • Stok ${p.stock} • ${p.category}',
                    style: const TextStyle(
                      color: Color(0xFF486078),
                      fontSize: 12,
                    ),
                  ),
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Opsi',
                    onSelected: (action) {
                      switch (action) {
                        case 'edit':
                          Get.toNamed(AppRoutes.productEdit, arguments: p);
                          break;
                        case 'toggle':
                          seller.toggleActive(p);
                          break;
                        case 'delete':
                          _confirmDelete(context, seller, p);
                          break;
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text('Aktif / Nonaktif'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Hapus',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                  onTap: () => Get.toNamed(AppRoutes.productEdit, arguments: p),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    SellerController seller,
    ProductModel p,
  ) {
    showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text(
          'Hapus "${p.name}"? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ).then((ok) {
      if (ok == true) {
        seller.deleteProduct(p);
      }
    });
  }
}
