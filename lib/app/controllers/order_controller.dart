import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/order_model.dart';

import '../services/sqlite_service.dart';

/// Checkout + order history controller.
///
/// ponytail: local simulated checkout (one order doc per shop, status selesai).
/// Swappable for Firestore `orders` collection next phase.
class OrderController extends GetxController {
  final _sql = SQLiteService();

  var isProcessing = RxBool(false);
  var lastOrderIds = RxList<String>([]);
  var history = RxList<OrderModel>([]);
  var historyLoading = RxBool(false);
  var historyError = RxnString();

  /// Place a simulated checkout for the given cart items.
  /// Returns list of created order IDs (one per shop) or null on failure.
  Future<List<String>?> checkout({
    required List<Map<String, dynamic>> cartItems,
    required String buyerUid,
    required Map<String, String> shopNames,
  }) async {
    isProcessing.value = true;
    update();
    try {
      final createdIds = <String>[];
      // Group by shop to create one order per shop.
      final byShop = <String, List<Map<String, dynamic>>>{};
      for (final item in cartItems) {
        final sid = item['shopId'] as String;
        byShop.putIfAbsent(sid, () => []).add(item);
      }
      final now = DateTime.now().toIso8601String();
      for (final entry in byShop.entries) {
        final shopId = entry.key;
        final items = entry.value
            .map(
              (e) => OrderItem(
                productId: e['productId'] as String,
                name: e['name'] as String,
                price: e['price'] as int,
                quantity: (e['quantity'] as num).toInt(),
              ),
            )
            .toList();
        int total = 0;
        for (final i in items) {
          total += i.subtotal;
        }
        final orderId = 'order-${DateTime.now().microsecondsSinceEpoch}';
        await _sql.insertOrder({
          'id': orderId,
          'shopId': shopId,
          'shopName': shopNames[shopId] ?? shopId,
          'buyerUid': buyerUid,
          'items': jsonEncode(items.map((e) => e.toMap()).toList()),
          'total': total,
          'status': 'selesai',
          'createdAt': now,
        });
        createdIds.add(orderId);
      }
      lastOrderIds.value = createdIds;
      return createdIds;
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Pesanan tidak tersimpan. $e',
        snackPosition: SnackPosition.BOTTOM,
        colorText: Colors.white,
      );
      return null;
    } finally {
      isProcessing.value = false;
      update();
    }
  }

  /// Load order history for a buyer.
  Future<void> loadHistory(String buyerUid) async {
    historyLoading.value = true;
    historyError.value = null;
    update();
    try {
      final rows = await _sql.fetchOrdersForBuyer(buyerUid);
      history.value = rows.map(OrderModel.fromMap).toList();
    } catch (e) {
      historyError.value = 'Gagal memuat riwayat. $e';
    } finally {
      historyLoading.value = false;
      update();
    }
  }
}
