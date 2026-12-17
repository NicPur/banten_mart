import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../models/product_model.dart';
import '../services/sqlite_service.dart';
import '../views/widgets/motion.dart';

/// Cart (guest + logged-in) backed by SQLite.
///
/// ponytail: local only; persists across app restarts. Swappable for
/// per-user server cart next phase.
class CartController extends GetxController {
  CartController({SQLiteService? sql}) : _sql = sql ?? SQLiteService();

  final SQLiteService _sql;

  var items = RxList<Map<String, dynamic>>([]);
  var totalItems = RxInt(0);
  var totalPrice = RxInt(0);
  var isBusy = RxBool(false);

  int get itemCount => totalItems.value;
  int get total => totalPrice.value;

  /// Load cart from SQLite.
  Future<void> load() async {
    try {
      final rows = await _sql.fetchCart();
      items.value = rows;
      _recalculate();
    } catch (_) {
      items.value = [];
      _recalculate();
    }
  }

  void _recalculate() {
    int count = 0;
    int price = 0;
    for (final r in items) {
      final qty = (r['quantity'] as num).toInt();
      count += qty;
      price += (r['price'] as int) * qty;
    }
    totalItems.value = count;
    totalPrice.value = price;
  }

  /// Add [qty] units of a product to the cart.
  Future<bool> add(ProductModel product, {int qty = 1}) async {
    if (isBusy.value) return false;
    isBusy.value = true;
    try {
      final added = await _sql.addToCart(
        productId: product.id,
        shopId: product.shopId,
        quantity: qty,
      );
      if (!added) {
        Get.snackbar(
          'Stok tidak cukup',
          'Periksa jumlah atau pilih produk lain.',
        );
        return false;
      }
      await load();
      _showAddToast();
      return true;
    } catch (_) {
      Get.snackbar('Keranjang belum berubah', 'Coba tambahkan produk lagi.');
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  void _showAddToast() {
    final context = Get.context;
    final reducedMotion =
        context != null && MediaQuery.disableAnimationsOf(context);
    Get.rawSnackbar(
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.transparent,
      padding: EdgeInsets.zero,
      duration: const Duration(milliseconds: 2400),
      animationDuration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      messageText: _CartToast(itemCount: totalItems.value),
    );
  }

  /// Decrease quantity of one unit.
  Future<void> decrease(String productId, String shopId) async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      await _sql.decreaseQty(productId, shopId);
      await load();
    } finally {
      isBusy.value = false;
    }
  }

  /// Remove item entirely.
  Future<void> remove(String productId, String shopId) async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      await _sql.removeItem(productId, shopId);
      await load();
    } finally {
      isBusy.value = false;
    }
  }

  /// Group cart items by shop.
  Map<String, List<Map<String, dynamic>>> groupByShop() {
    final map = <String, List<Map<String, dynamic>>>{};
    for (final item in items) {
      final shopId = item['shopId'] as String;
      map.putIfAbsent(shopId, () => []).add(item);
    }
    return map;
  }

  int shopTotal(String shopId) {
    int t = 0;
    for (final item in items) {
      if (item['shopId'] == shopId) {
        t += (item['price'] as int) * (item['quantity'] as num).toInt();
      }
    }
    return t;
  }
}

class _CartToast extends StatelessWidget {
  final int itemCount;

  const _CartToast({required this.itemCount});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 16,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC1E2FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF125EAD),
                      size: 22,
                    ),
                  )
                  .pasarAnimate(context)
                  .fadeIn(duration: 190.ms)
                  .scale(
                    begin: const Offset(.74, .74),
                    duration: 230.ms,
                    curve: Curves.easeOutCubic,
                  ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Produk masuk keranjang',
                      style: TextStyle(
                        color: Color(0xFF132C4A),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$itemCount item di keranjang',
                      style: const TextStyle(
                        color: Color(0xFF486078),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
