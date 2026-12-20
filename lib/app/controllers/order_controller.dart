import 'package:get/get.dart';

import '../models/order_model.dart';
import '../models/shop_model.dart';
import '../models/user_model.dart';
import '../services/buyer_firestore_service.dart';
import '../services/sqlite_service.dart';
import 'catalog_controller.dart';

/// Checkout + order history controller.
///
/// Checkout dibaca dari keranjang lokal SQLite lalu ditulis ke
/// Firestore (`orders`, satu dokumen per toko, status awal `diproses`)
/// supaya langsung terlihat di "Pesanan Masuk" penjual. Keranjang
/// dikosongkan hanya setelah batch Firestore sukses.
class OrderController extends GetxController {
  OrderController({SQLiteService? sql, BuyerFirestoreService? firestore})
    : _sql = sql ?? SQLiteService(),
      _firestore = firestore ?? BuyerFirestoreService();

  final SQLiteService _sql;
  final BuyerFirestoreService _firestore;

  var isProcessing = RxBool(false);
  var lastOrderIds = RxList<String>([]);
  var history = RxList<OrderModel>([]);
  var historyLoading = RxBool(false);
  var historyError = RxnString();
  final checkoutError = RxnString();

  /// Place a checkout for the given cart items.
  /// Returns list of created order IDs (one per shop) or null on failure.
  Future<List<String>?> checkout(UserModel buyer) async {
    if (isProcessing.value || !buyer.isBuyer) return null;
    isProcessing.value = true;
    checkoutError.value = null;
    try {
      final cartItems = await _sql.fetchCart();
      if (cartItems.isEmpty) return null;
      final createdIds = await _firestore.placeOrder(
        buyerUid: buyer.id,
        cartItems: cartItems,
        shopsById: _knownShopsById(),
      );
      await _sql.clearCart();
      lastOrderIds.value = createdIds;
      return createdIds;
    } on StateError {
      checkoutError.value = 'Stok atau harga berubah. Perbarui isi keranjang.';
      return null;
    } catch (_) {
      checkoutError.value = 'Pesanan belum tersimpan. Coba lagi.';
      return null;
    } finally {
      isProcessing.value = false;
    }
  }

  /// Nama toko untuk dokumen order: dari katalog yang sudah dimuat bila
  /// controller-nya ter-register, selain itu fallback ke shopId.
  Map<String, ShopModel> _knownShopsById() {
    if (!Get.isRegistered<CatalogController>()) return const {};
    return {for (final s in Get.find<CatalogController>().shops) s.id: s};
  }

  /// Load order history for a buyer.
  Future<void> loadHistory(String buyerUid) async {
    historyLoading.value = true;
    historyError.value = null;
    try {
      history.value = await _firestore.fetchOrdersForBuyer(buyerUid);
    } catch (e) {
      historyError.value = 'Gagal memuat riwayat. $e';
    } finally {
      historyLoading.value = false;
    }
  }
}
