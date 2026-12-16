import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../models/product_model.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/order_controller.dart';
import '../../controllers/catalog_controller.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    final order = Get.put(OrderController());
    final auth = Get.find<AuthController>();

    // ponytail: demo checkout uses the logged-in user's uid; guest checkout
    // redirects to login first. Real Firebase auth flow goes here next phase.
    final buyerUid = auth.user.value?.id ?? 'guest';
    final isGuest = auth.user.value == null;

    Future<void> _placeOrder() async {
      if (cart.items.isEmpty) return;
      final catalog = Get.find<CatalogController>();
      final shopNames = <String, String>{};
      for (final s in catalog.shops) {
        shopNames[s.id] = s.name;
      }
      final ok = await order.checkout(
        cartItems: cart.items,
        buyerUid: buyerUid,
        shopNames: shopNames,
      );
      if (ok != null && ok.isNotEmpty) {
        // Clear the cart after a successful order.
        await cart.clear();
        Get.toNamed(AppRoutes.orderSuccess, arguments: ok);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout Simulasi'),
        actions: [
          if (isGuest)
            IconButton(
              icon: const Icon(Icons.login),
              tooltip: 'Masuk',
              onPressed: () => Get.toNamed(AppRoutes.login),
            ),
        ],
      ),
      body: Obx(() {
        if (cart.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Keranjang kosong.',
                  style: TextStyle(color: Color(0xFF486078)),
                ),
                const SizedBox(height: 12),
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
        final catalog = Get.find<CatalogController>();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Ringkasan Pesanan',
              style: TextStyle(
                color: Color(0xFF132C4A),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            for (final entry in grouped.entries)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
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
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final item in entry.value)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item['name']} × ${(item['quantity'] as num).toInt()}',
                                  style: const TextStyle(
                                    color: Color(0xFF486078),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Text(
                                ProductModel.formatRupiah(
                                  cart.shopTotal(entry.key),
                                ),
                                style: const TextStyle(
                                  color: Color(0xFF125EAD),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Ongkir',
                            style: TextStyle(color: Color(0xFF486078)),
                          ),
                          const Text(
                            'Rp0 (ambil sendiri)',
                            style: TextStyle(color: Color(0xFF486078)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFC1E2FF),
                    Color(0xFFDDECFF),
                    Color(0xFFFFF8E8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                          color: Color(0xFF132C4A),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        ProductModel.formatRupiah(cart.totalPrice.value),
                        style: const TextStyle(
                          color: Color(0xFF125EAD),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: order.isProcessing.value ? null : _placeOrder,
                    child: order.isProcessing.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Bayar Simulasi'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isGuest
                        ? 'Masuk untuk menyelesaikan pesanan.'
                        : 'Simulasi — tanpa pembayaran sungguhan.',
                    style: const TextStyle(
                      color: Color(0xFF486078),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
