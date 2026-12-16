import '../widgets/motion.dart';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../models/product_model.dart';
import '../../models/shop_model.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/auth_controller.dart';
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
                ).pasarAnimate(context).fadeIn(duration: 250.ms),
                const SizedBox(height: 12),
                const Text(
                  'Keranjang kosong',
                  style: TextStyle(color: Color(0xFF486078)),
                ).pasarAnimate(context).fadeIn(delay: 100.ms, duration: 250.ms),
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
                          // Shop logo circle (first letter)
                          _ShopLogo(shopId: entry.key, shops: catalog.shops),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  catalog.shops
                                          .where((s) => s.id == entry.key)
                                          .map((s) => s.name)
                                          .firstOrNull ??
                                      entry.key,
                                  style: const TextStyle(
                                    color: Color(0xFF132C4A),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${entry.value.length} item',
                                  style: const TextStyle(
                                    color: Color(0xFF486078),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            ProductModel.formatRupiah(
                              cart.shopTotal(entry.key),
                            ),
                            style: const TextStyle(
                              color: Color(0xFF125EAD),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 16, color: Color(0xFFDCE7F1)),
                      for (final item in entry.value)
                        _CartRow(
                          item: item,
                          shops: catalog.shops,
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
              ).pasarAnimate(context).fadeIn(duration: 250.ms),
              const SizedBox(height: 8),
            ],
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFDCE7F1)),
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
                      AnimatedSwitcher(
                        duration: pasarDuration(
                          context,
                          const Duration(milliseconds: 150),
                        ),
                        child: Text(
                          ProductModel.formatRupiah(cart.totalPrice.value),
                          key: ValueKey(cart.totalPrice.value),
                          style: const TextStyle(
                            color: Color(0xFF132C4A),
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: cart.isBusy.value
                        ? null
                        : () {
                            if (Get.find<AuthController>().isBuyer) {
                              Get.toNamed(AppRoutes.checkout);
                            } else {
                              Get.toNamed(
                                AppRoutes.login,
                                arguments: AppRoutes.checkout,
                              );
                            }
                          },
                    icon: const Icon(Icons.shopping_cart_checkout),
                    label: const Text('Checkout'),
                  ),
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

/// Small circular logo showing the first letter of the shop name.
class _ShopLogo extends StatelessWidget {
  final String shopId;
  final List<ShopModel> shops;

  const _ShopLogo({required this.shopId, required this.shops});

  @override
  Widget build(BuildContext context) {
    final shop = shops.where((s) => s.id == shopId).firstOrNull;
    final initial = (shop?.name.isNotEmpty ?? false)
        ? shop!.name[0].toUpperCase()
        : '?';
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0xFFC1E2FF),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            color: Color(0xFF125EAD),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  final Map<String, dynamic> item;
  final List<ShopModel> shops;
  final VoidCallback onInc;
  final VoidCallback onDec;
  final VoidCallback onRemove;

  const _CartRow({
    required this.item,
    required this.shops,
    required this.onInc,
    required this.onDec,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final name = item['name'] as String;
    final price = item['price'] as int;
    final qty = (item['quantity'] as num).toInt();
    final shopId = item['shopId'] as String;
    final shop = shops.where((s) => s.id == shopId).firstOrNull;
    final shopInitial = shop != null && shop.name.isNotEmpty
        ? shop.name[0].toUpperCase()
        : '?';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Row(
        children: [
          // Shop logo circle
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFC1E2FF),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                shopInitial,
                style: const TextStyle(
                  color: Color(0xFF125EAD),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Product name + price
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFF132C4A),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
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
          // − button (left of qty)
          IconButton(
            icon: const Icon(
              Icons.remove_circle_outline,
              color: Color(0xFF486078),
              size: 22,
            ),
            onPressed: onDec,
            tooltip: 'Kurangi',
            visualDensity: VisualDensity.comfortable,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
          // Quantity
          SizedBox(
            width: 36,
            child: Center(
              child: AnimatedSwitcher(
                duration: pasarDuration(
                  context,
                  const Duration(milliseconds: 150),
                ),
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
          // + button (right of qty)
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline,
              color: Color(0xFF125EAD),
              size: 22,
            ),
            onPressed: onInc,
            tooltip: 'Tambah',
            visualDensity: VisualDensity.comfortable,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
          // Delete
          IconButton(
            icon: const Icon(
              Icons.delete_outline,
              color: Color(0xFF486078),
              size: 20,
            ),
            onPressed: onRemove,
            tooltip: 'Hapus',
            visualDensity: VisualDensity.comfortable,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
        ],
      ),
    );
  }
}
