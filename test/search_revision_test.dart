import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:pasar_banten/app/controllers/cart_controller.dart';
import 'package:pasar_banten/app/controllers/catalog_controller.dart';
import 'package:pasar_banten/app/models/product_model.dart';
import 'package:pasar_banten/app/routes/app_pages.dart';
import 'package:pasar_banten/app/services/sqlite_service.dart';
import 'package:pasar_banten/app/views/pages/search_page.dart';
import 'package:pasar_banten/app/views/widgets/motion.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('search debounces and committed filters preserve the keyword', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 760);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final catalog = _SearchCatalog();
    Get.put<CatalogController>(catalog);
    await tester.pumpWidget(const MaterialApp(home: SearchPage()));

    await tester.enterText(find.byType(TextField), 'tas');
    await tester.pump(const Duration(milliseconds: 200));
    expect(catalog.calls, isEmpty);
    await tester.pump(const Duration(milliseconds: 100));
    expect(catalog.calls.single, ('tas', null, null, null));

    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fashion'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Minimum'),
      '15000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Maksimum'),
      '10000',
    );
    await tester.tap(find.text('Terapkan filter'));
    await tester.pumpAndSettle();
    expect(find.text('Di bawah harga minimum'), findsOneWidget);
    expect(catalog.calls.length, 1);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Maksimum'),
      '45000',
    );
    await tester.tap(find.text('Terapkan filter'));
    await tester.pumpAndSettle();
    expect(catalog.calls.last, ('tas', 'fashion', 15000, 45000));
    expect(find.text('Rp15.000–Rp45.000'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus kata kunci'));
    await tester.pumpAndSettle();
    expect(catalog.calls.last, ('', 'fashion', 15000, 45000));
    expect(tester.takeException(), isNull);
  });

  testWidgets('tab entrance preserves an unfinished search field', (
    tester,
  ) async {
    Future<void> show(int index, {bool reduced = false}) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Scaffold(
            body: PasarTabEntrance(
              entrance: index == 0 ? PasarEntrance.search : PasarEntrance.cart,
              child: IndexedStack(
                index: index,
                children: const [
                  TextField(key: ValueKey('query')),
                  Text('Keranjang', key: ValueKey('cart')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await show(0);
    await tester.enterText(find.byKey(const ValueKey('query')), 'emporium');
    await show(1);
    final cart = find.byKey(const ValueKey('cart'));
    final entranceX = tester.getTopLeft(cart).dx;
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(cart).dx, lessThan(entranceX));
    await show(0, reduced: true);
    await tester.pumpAndSettle();
    expect(find.text('emporium'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('each full-screen route has its own entrance style', () {
    final styles = AppPages.routes.map(
      (page) => (page.customTransition as PasarPageTransition).entrance,
    );
    expect(styles.toSet().length, AppPages.routes.length);
  });

  testWidgets(
    'cart success renders its notification after the count is loaded',
    (tester) async {
      final cart = CartController(sql: _CartSql());
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: TextButton(
              onPressed: () => cart.add(_product),
              child: const Text('Tambah'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Tambah'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Produk masuk keranjang'), findsOneWidget);
      expect(find.text('1 item di keranjang'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 3));
    },
  );
}

final _product = ProductModel.demo(0);

class _SearchCatalog extends CatalogController {
  final calls = <(String, String?, int?, int?)>[];

  @override
  Future<void> init({bool requestLocation = true}) async {
    products.assignAll([_product]);
  }

  @override
  Future<void> search({
    required String query,
    required String? category,
    required int? priceMin,
    required int? priceMax,
  }) async {
    calls.add((query, category, priceMin, priceMax));
    foundProducts.value = [_product];
  }
}

class _CartSql extends SQLiteService {
  @override
  Future<bool> addToCart({
    required String productId,
    required String shopId,
    required int quantity,
  }) async => true;

  @override
  Future<List<Map<String, dynamic>>> fetchCart() async => [
    {'quantity': 1, 'price': _product.price},
  ];
}
