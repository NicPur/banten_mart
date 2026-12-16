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
    final order = Get.find<OrderController>();
    final auth = Get.find<AuthController>();

    Future<void> placeOrder() async {
      if (cart.items.isEmpty || cart.isBusy.value || order.isProcessing.value) {
        return;
      }
      final buyer = auth.user.value;
      if (buyer == null || !buyer.isBuyer) {
        Get.toNamed(AppRoutes.login, arguments: AppRoutes.checkout);
        return;
      }
      final ok = await order.checkout(buyer);
      if (ok != null && ok.isNotEmpty) {
        await cart.load();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pembayaran simulasi berhasil')),
          snackBarAnimationStyle: MediaQuery.disableAnimationsOf(context)
              ? AnimationStyle.noAnimation
              : null,
        );
        Get.offNamed(AppRoutes.orderSuccess, arguments: ok.length);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout Simulasi')),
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
                  onPressed: () => Get.offAllNamed(AppRoutes.buyerShell),
                  icon: const Icon(Icons.home),
                  label: const Text('Ke Katalog'),
                ),
              ],
            ),
          );
        }
        final grouped = cart.groupByShop();
        final catalog = Get.find<CatalogController>();
        final shops = {for (final shop in catalog.shops) shop.id: shop};
        final isGuest = !auth.isBuyer;
        final processing = order.isProcessing.value;
        final reduceMotion = MediaQuery.disableAnimationsOf(context);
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
                        shops[entry.key]?.name ?? entry.key,
                        style: const TextStyle(
                          color: Color(0xFF132C4A),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (shops[entry.key] case final shop?)
                        Text(
                          shop.address,
                          style: const TextStyle(color: Color(0xFF486078)),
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
                                  (item['price'] as int) *
                                      (item['quantity'] as int),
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
                color: Colors.white,
                border: Border.all(color: const Color(0xFFDCE7F1)),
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
                    onPressed: processing || cart.isBusy.value
                        ? null
                        : placeOrder,
                    child: AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 150),
                      child: Text(
                        processing
                            ? 'Menyimpan pesanan…'
                            : isGuest
                            ? 'Masuk untuk checkout'
                            : 'Bayar simulasi',
                        key: ValueKey(processing),
                      ),
                    ),
                  ),
                  if (order.checkoutError.value case final message?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    isGuest
                        ? 'Masuk untuk menyelesaikan pesanan.'
                        : 'Pembayaran ini simulasi.',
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
