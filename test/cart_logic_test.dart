import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pasar_banten/app/controllers/cart_controller.dart';
import 'package:pasar_banten/app/controllers/order_controller.dart';
import 'package:pasar_banten/app/models/product_model.dart';
import 'package:pasar_banten/app/models/user_model.dart';
import 'package:pasar_banten/app/routes/app_routes.dart';
import 'package:pasar_banten/app/services/sqlite_service.dart';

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
      final order = OrderController(sql: sql);
      final first = order.checkout(UserModel.demoBuyer());
      expect(order.isProcessing.value, isTrue);
      expect(await order.checkout(UserModel.demoBuyer()), isNull);
      expect(order.lastOrderIds, isEmpty);
      sql.commit.complete(['order-a', 'order-b']);
      expect(await first, ['order-a', 'order-b']);
      expect(order.lastOrderIds, ['order-a', 'order-b']);
      expect(order.isProcessing.value, isFalse);
      expect(sql.submissions, 1);
    },
  );

  test('seller and failed checkout never get a success result', () async {
    final sql = _FakeSql();
    final order = OrderController(sql: sql);
    expect(await order.checkout(UserModel.demoSeller()), isNull);
    expect(sql.submissions, 0);
    final failed = order.checkout(UserModel.demoBuyer());
    sql.commit.completeError(StateError('Stok berubah'));
    expect(await failed, isNull);
    expect(order.checkoutError.value, contains('Stok'));
    expect(order.lastOrderIds, isEmpty);
  });
}

class _FakeSql extends SQLiteService {
  final commit = Completer<List<String>>();
  int submissions = 0;

  @override
  Future<List<Map<String, dynamic>>> fetchCart() async => [
    {'productId': 'p1', 'shopId': 's1', 'quantity': 2, 'price': 18000},
    {'productId': 'p2', 'shopId': 's2', 'quantity': 1, 'price': 65000},
  ];

  @override
  Future<List<String>> completeCheckout(String buyerUid) {
    submissions++;
    return commit.future;
  }
}
