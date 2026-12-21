import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:banten_mart/app/controllers/cart_controller.dart';
import 'package:banten_mart/app/controllers/order_controller.dart';
import 'package:banten_mart/app/models/product_model.dart';
import 'package:banten_mart/app/models/shop_model.dart';
import 'package:banten_mart/app/models/user_model.dart';
import 'package:banten_mart/app/routes/app_routes.dart';
import 'package:banten_mart/app/services/buyer_firestore_service.dart';
import 'package:banten_mart/app/services/sqlite_service.dart';

const _buyer = UserModel(
  id: 'buyer-1',
  name: 'Budi',
  email: 'budi@mail.id',
  role: 'buyer',
);
const _seller = UserModel(
  id: 'seller-1',
  name: 'Siti',
  email: 'siti@mail.id',
  role: 'seller',
);

void main() {
  test('formats rupiah without floating point', () {
    expect(ProductModel.formatRupiah(0), 'Rp0');
    expect(ProductModel.formatRupiah(45000), 'Rp45.000');
    expect(ProductModel.formatRupiah(1000000), 'Rp1.000.000');
  });

  test('loads the real controller totals and groups across shops', () async {
    final cart = CartController(sql: _FakeSql());
    await cart.load();
    expect(cart.itemCount, 3);
    expect(cart.total, 101000);
    expect(cart.groupByShop().keys, ['s1', 's2']);
    expect(cart.shopTotal('s1'), 36000);
  });

  test(
    'guest checkout resumes after buyer login, seller opens seller shell',
    () {
      expect(
        AppRoutes.afterAuth(seller: false, checkout: true),
        AppRoutes.checkout,
      );
      expect(
        AppRoutes.afterAuth(seller: false, checkout: false),
        AppRoutes.buyerShell,
      );
      expect(
        AppRoutes.afterAuth(seller: true, checkout: true),
        AppRoutes.sellerShell,
      );
    },
  );

  test(
    'checkout blocks a double tap and reports success only after commit',
    () async {
      final sql = _FakeSql();
      final firestore = _FakeBuyerFirestore();
      final order = OrderController(sql: sql, firestore: firestore);
      final first = order.checkout(_buyer);
      expect(order.isProcessing.value, isTrue);
      expect(await order.checkout(_buyer), isNull);
      expect(order.lastOrderIds, isEmpty);
      firestore.commit.complete(['order-a', 'order-b']);
      expect(await first, ['order-a', 'order-b']);
      expect(order.lastOrderIds, ['order-a', 'order-b']);
      expect(order.isProcessing.value, isFalse);
      expect(firestore.submissions, 1);
      expect(sql.cleared, isTrue);
    },
  );

  test('seller and failed checkout never get a success result', () async {
    final sql = _FakeSql();
    final firestore = _FakeBuyerFirestore();
    final order = OrderController(sql: sql, firestore: firestore);
    expect(await order.checkout(_seller), isNull);
    expect(firestore.submissions, 0);
    final failed = order.checkout(_buyer);
    firestore.commit.completeError(StateError('Stok berubah'));
    expect(await failed, isNull);
    expect(order.checkoutError.value, contains('Stok'));
    expect(order.lastOrderIds, isEmpty);
    expect(sql.cleared, isFalse);
  });
}

class _FakeSql extends SQLiteService {
  bool cleared = false;

  @override
  Future<List<Map<String, dynamic>>> fetchCart() async => [
    {'productId': 'p1', 'shopId': 's1', 'quantity': 2, 'price': 18000},
    {'productId': 'p2', 'shopId': 's2', 'quantity': 1, 'price': 65000},
  ];

  @override
  Future<void> clearCart() async {
    cleared = true;
  }
}

class _FakeBuyerFirestore extends BuyerFirestoreService {
  final commit = Completer<List<String>>();
  int submissions = 0;

  @override
  Future<List<String>> placeOrder({
    required String buyerUid,
    required List<Map<String, dynamic>> cartItems,
    required Map<String, ShopModel> shopsById,
  }) {
    submissions++;
    return commit.future;
  }
}
