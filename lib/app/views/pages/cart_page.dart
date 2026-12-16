import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../models/product_model.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/catalog_controller.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    final catalog = Get.find<CatalogController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: Obx(() {
        if (cart.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.shopping_cart_outlined,
                  size: 48,
                  color: Color(0xFF486078),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Keranjang kosong',
                  style: TextStyle(color: Color(0xFF486078)),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => Get.offNamed(AppRoutes.buyerShell),
                  icon: const Icon(Icons.home),
                  label: const Text('Ke Katalog'),
                ),
              ],
            ),
          );
        }
        final grouped = cart.groupByShop();
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            for (final entry in grouped.entries) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              catalog.shops
                                      .where((s) => s.id == entry.key)
                                      .map((s) => s.name)
                                      .firstOrNull ??
                                  entry.key,
                              style: const TextStyle(
                                color: Color(0xFF132C4A),
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Text(
                            ProductModel.formatRupiah(
                              cart.shopTotal(entry.key),
                            ),
                            style: const TextStyle(
                              color: Color(0xFF125EAD),
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      for (final item in entry.value)
                        _CartRow(
                          item: item,
                          onInc: () => cart.add(_findProduct(item)),
                          onDec: () => cart.decrease(
                            item['productId'] as String,
                            item['shopId'] as String,
                          ),
                          onRemove: () => cart.remove(
                            item['productId'] as String,
                            item['shopId'] as String,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: const Border(
                  bottom: BorderSide(color: Color(0xFFDCE7F1)),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total (${cart.totalItems.value} item)',
                        style: const TextStyle(
                          color: Color(0xFF486078),
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        ProductModel.formatRupiah(cart.totalPrice.value),
                        style: const TextStyle(
                          color: Color(0xFF132C4A),
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: cart.isBusy.value
                        ? null
                        : () => Get.toNamed(AppRoutes.checkout),
                    child: const Text('Checkout'),
                  ).animate().fadeIn(duration: 200.ms),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  ProductModel _findProduct(Map<String, dynamic> item) {
    final catalog = Get.find<CatalogController>();
    return catalog.products
            .where((p) => p.id == item['productId'])
            .firstOrNull ??
        ProductModel(
          id: item['productId'] as String,
          shopId: item['shopId'] as String,
          name: item['name'] as String,
          price: item['price'] as int,
          stock: 0,
          category: '',
        );
  }
}

class _CartRow extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onInc;
  final VoidCallback onDec;
  final VoidCallback onRemove;

  const _CartRow({
    required this.item,
    required this.onInc,
    required this.onDec,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final name = item['name'] as String;
    final price = item['price'] as int;
    final qty = (item['quantity'] as num).toInt();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFF132C4A),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  ProductModel.formatRupiah(price),
                  style: const TextStyle(
                    color: Color(0xFF486078),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Color(0xFF486078),
                  size: 24,
                ),
                onPressed: onDec,
                tooltip: 'Kurangi',
                iconSize: 24,
                visualDensity: VisualDensity.comfortable,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              ),
              SizedBox(
                width: 40,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    child: Text(
                      '$qty',
                      key: ValueKey(qty),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF132C4A),
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: Color(0xFF125EAD),
                  size: 24,
                ),
                onPressed: onInc,
                tooltip: 'Tambah',
                iconSize: 24,
                visualDensity: VisualDensity.comfortable,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Color(0xFF486078),
                  size: 24,
                ),
                onPressed: onRemove,
                tooltip: 'Hapus item',
                iconSize: 24,
                visualDensity: VisualDensity.comfortable,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
