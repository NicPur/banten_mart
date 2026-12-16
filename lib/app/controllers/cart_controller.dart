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
    update();
  }

  /// Add one unit of a product to the cart.
  Future<void> add(ProductModel product) async {
    isBusy.value = true;
    update();
    try {
      await _sql.addToCart(
        productId: product.id,
        shopId: product.shopId,
        name: product.name,
        price: product.price,
      );
      await load();
      Get.snackbar(
        'Ditambahkan',
        '${product.name} masuk keranjang.',
        snackPosition: SnackPosition.BOTTOM,
        colorText: Colors.white,
        margin: const EdgeInsets.only(bottom: 72),
      );
    } finally {
      isBusy.value = false;
      update();
    }
  }

  /// Decrease quantity of one unit.
  Future<void> decrease(String productId, String shopId) async {
    isBusy.value = true;
    update();
    try {
      await _sql.decreaseQty(productId, shopId);
      await load();
    } finally {
      isBusy.value = false;
      update();
    }
  }

  /// Remove item entirely.
  Future<void> remove(String productId, String shopId) async {
    isBusy.value = true;
    update();
    try {
      await _sql.removeItem(productId, shopId);
      await load();
    } finally {
      isBusy.value = false;
      update();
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
    update();
    try {
      await _sql.clearCart();
      items.value = [];
      _recalculate();
    } finally {
      isBusy.value = false;
      update();
    }
  }
}
