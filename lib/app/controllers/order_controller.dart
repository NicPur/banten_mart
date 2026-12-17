import 'package:get/get.dart';

import '../models/order_model.dart';
import '../models/user_model.dart';

import '../services/sqlite_service.dart';

/// Checkout + order history controller.
///
/// ponytail: local simulated checkout (one order doc per shop, status selesai).
/// Swappable for Firestore `orders` collection next phase.
class OrderController extends GetxController {
  OrderController({SQLiteService? sql}) : _sql = sql ?? SQLiteService();

  final SQLiteService _sql;

  var isProcessing = RxBool(false);
  var lastOrderIds = RxList<String>([]);
  var history = RxList<OrderModel>([]);
  var historyLoading = RxBool(false);
  var historyError = RxnString();
  final checkoutError = RxnString();

  /// Place a simulated checkout for the given cart items.
  /// Returns list of created order IDs (one per shop) or null on failure.
  Future<List<String>?> checkout(UserModel buyer) async {
    if (isProcessing.value || !buyer.isBuyer) return null;
    isProcessing.value = true;
    checkoutError.value = null;
    try {
      final createdIds = await _sql.completeCheckout(buyer.id);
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

  /// Load order history for a buyer.
  Future<void> loadHistory(String buyerUid) async {
    historyLoading.value = true;
    historyError.value = null;
    try {
      final rows = await _sql.fetchOrdersForBuyer(buyerUid);
      history.value = rows.map(OrderModel.fromMap).toList();
    } catch (e) {
      historyError.value = 'Gagal memuat riwayat. $e';
    } finally {
      historyLoading.value = false;
    }
  }
}
