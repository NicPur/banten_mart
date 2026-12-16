import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/product_model.dart';
import '../services/sqlite_service.dart';

/// Cart (guest + logged-in) backed by SQLite.
///
/// ponytail: local only; persists across app restarts. Swappable for
/// per-user server cart next phase.
class CartController extends GetxController {
  final _sql = SQLiteService();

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

  /// Add one unit of a product to the cart.
  Future<void> add(ProductModel product) async {
    isBusy.value = true;
    try {
      await _sql.addToCart(
        productId: product.id,
        shopId: product.shopId,
        name: product.name,
        price: product.price,
      );
      await load();
      _showAddToast();
    } finally {
      isBusy.value = false;
    }
  }

  /// Show a top-anchored toast: scales up from small, then fades out.
  /// Position stays at top; no page transition.
  void _showAddToast() {
    Get.snackbar(
      'Ditambahkan',
      '${totalItems.value} item di keranjang',
      snackPosition: SnackPosition.TOP,
      colorText: Colors.white,
      backgroundColor: const Color(0xFF125EAD),
      margin: const EdgeInsets.only(left: 16, right: 16, top: 8),
      duration: const Duration(milliseconds: 1800),
      animationDuration: const Duration(milliseconds: 250),
      icon: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.add_shopping_cart,
          color: Colors.white,
          size: 20,
        ),
      ),
      borderRadius: 0,
    );
  }

  /// Decrease quantity of one unit.
  Future<void> decrease(String productId, String shopId) async {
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

  /// Clear the cart after a successful order.
  Future<void> clear() async {
    isBusy.value = true;
    try {
      await _sql.clearCart();
      items.value = [];
      _recalculate();
    } finally {
      isBusy.value = false;
    }
  }
}
