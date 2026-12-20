import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:banten_mart/app/controllers/catalog_controller.dart';
import 'package:banten_mart/app/controllers/order_controller.dart';
import 'package:banten_mart/app/models/order_model.dart';
import 'package:banten_mart/app/models/product_model.dart';
import 'package:banten_mart/app/models/shop_model.dart';
import 'package:banten_mart/app/models/user_model.dart';
import 'package:banten_mart/app/services/buyer_firestore_service.dart';
import 'package:banten_mart/app/services/sqlite_service.dart';

void main() {
  tearDown(Get.reset);

  test('catalog loads shops and only active products from Firestore',
      () async {
    final fake = _FakeBuyerFirestore()
      ..shops['s1'] = _shop('s1', 'Toko Kopi')
      ..products['p1'] = _product(
        id: 'p1',
        shopId: 's1',
        name: 'Kopi Pandeglang',
        price: 45000,
        stock: 10,
      )
      ..products['p2'] = _product(
        id: 'p2',
        shopId: 's1',
        name: 'Kopi Nonaktif',
        price: 30000,
        stock: 5,
        isActive: false,
      );
    final catalog = CatalogController(firestore: fake, sql: _FakeSql());

    await catalog.init(requestLocation: false);

    expect(catalog.shops.map((s) => s.id), ['s1']);
    expect(catalog.products.map((p) => p.id), ['p1']);
    expect(catalog.loadError.value, isNull);
  });

  test('search filters in-memory by keyword, category, and price range',
      () async {
    final fake = _FakeBuyerFirestore()
      ..shops['s1'] = _shop('s1', 'Toko Kopi')
      ..shops['s2'] = _shop('s2', 'Batik Ciomas')
      ..products['p1'] = _product(
        id: 'p1',
        shopId: 's1',
        name: 'Kopi Pandeglang',
        price: 45000,
        stock: 10,
      )
      ..products['p2'] = _product(
        id: 'p2',
        shopId: 's2',
        name: 'Batik Motif',
        price: 150000,
        stock: 3,
        category: 'fashion',
      );
    final catalog = CatalogController(firestore: fake, sql: _FakeSql());
    await catalog.init(requestLocation: false);

    await catalog.search(
      query: 'kopi',
      category: null,
      priceMin: null,
      priceMax: null,
    );
    expect(catalog.foundProducts.value?.map((p) => p.id), ['p1']);
    expect(catalog.foundShops.map((s) => s.id), ['s1']);

    await catalog.search(
      query: '',
      category: 'fashion',
      priceMin: 100000,
      priceMax: null,
    );
    expect(catalog.foundProducts.value?.map((p) => p.id), ['p2']);

    await catalog.search(
      query: '',
      category: null,
      priceMin: 200000,
      priceMax: 100000,
    );
    expect(catalog.searchError.value, contains('minimum'));
  });

  test('productsForShop returns only that shop active products', () async {
    final fake = _FakeBuyerFirestore()
      ..products['p1'] = _product(id: 'p1', shopId: 's1', stock: 1)
      ..products['p2'] = _product(id: 'p2', shopId: 's2', stock: 1)
      ..products['p3'] = _product(
        id: 'p3',
        shopId: 's1',
        stock: 1,
        isActive: false,
      );
    final catalog = CatalogController(firestore: fake, sql: _FakeSql());

    final result = await catalog.productsForShop('s1');

    expect(result.map((p) => p.id), ['p1']);
  });

  test(
    'placeOrder writes one diproses order per shop and decrements stock',
    () async {
      final fake = _FakeBuyerFirestore()
        ..shops['s1'] = _shop('s1', 'Toko Kopi')
        ..shops['s2'] = _shop('s2', 'Toko Batik')
        ..products['p1'] = _product(
          id: 'p1',
          shopId: 's1',
          name: 'Kopi Pandeglang',
          price: 45000,
          stock: 10,
        )
        ..products['p2'] = _product(
          id: 'p2',
          shopId: 's1',
          name: 'Gula Aren',
          price: 25000,
          stock: 8,
        )
        ..products['p3'] = _product(
          id: 'p3',
          shopId: 's2',
          name: 'Batik Motif',
          price: 150000,
          stock: 3,
        );

      final ids = await fake.placeOrder(
        buyerUid: 'buyer-1',
        cartItems: [
          {'productId': 'p1', 'shopId': 's1', 'quantity': 2, 'price': 45000},
          {'productId': 'p2', 'shopId': 's1', 'quantity': 1, 'price': 25000},
          {'productId': 'p3', 'shopId': 's2', 'quantity': 1, 'price': 150000},
        ],
        shopsById: {for (final s in fake.shops.values) s.id: s},
      );

      expect(ids.length, 2);
      expect(fake.orders.length, 2);

      final kopiOrder = fake.orders.values
          .firstWhere((o) => o.shopId == 's1');
      expect(kopiOrder.shopName, 'Toko Kopi');
      expect(kopiOrder.buyerUid, 'buyer-1');
      expect(kopiOrder.status, 'diproses');
      expect(kopiOrder.items.length, 2);
      expect(kopiOrder.items.first.name, 'Kopi Pandeglang');
      expect(kopiOrder.items.first.subtotal, 90000);
      expect(kopiOrder.total, 115000);

      final batikOrder =
          fake.orders.values.firstWhere((o) => o.shopId == 's2');
      expect(batikOrder.total, 150000);

      expect(fake.products['p1']!.stock, 8);
      expect(fake.products['p2']!.stock, 7);
      expect(fake.products['p3']!.stock, 2);
    },
  );

  test('placeOrder throws StateError on stale stock or price, writes '
      'nothing', () async {
    final fake = _FakeBuyerFirestore()
      ..products['p1'] = _product(
        id: 'p1',
        shopId: 's1',
        price: 45000,
        stock: 1,
      );

    await expectLater(
      fake.placeOrder(
        buyerUid: 'buyer-1',
        cartItems: [
          {'productId': 'p1', 'shopId': 's1', 'quantity': 2, 'price': 45000},
        ],
        shopsById: const {},
      ),
      throwsStateError,
    );
    expect(fake.orders, isEmpty);
    expect(fake.products['p1']!.stock, 1);

    await expectLater(
      fake.placeOrder(
        buyerUid: 'buyer-1',
        cartItems: [
          {'productId': 'p1', 'shopId': 's1', 'quantity': 1, 'price': 40000},
        ],
        shopsById: const {},
      ),
      throwsStateError,
    );
    expect(fake.orders, isEmpty);
    expect(fake.products['p1']!.stock, 1);
  });

  test('fetchOrdersForBuyer filters by buyer and sorts newest first',
      () async {
    final fake = _FakeBuyerFirestore()
      ..orders['o1'] = _order(
        id: 'o1',
        buyerUid: 'buyer-1',
        createdAt: DateTime(2026, 12, 17, 10),
      )
      ..orders['o2'] = _order(
        id: 'o2',
        buyerUid: 'buyer-1',
        createdAt: DateTime(2026, 12, 18, 10),
      )
      ..orders['o3'] = _order(
        id: 'o3',
        buyerUid: 'buyer-2',
        createdAt: DateTime(2026, 12, 19, 10),
      );

    final result = await fake.fetchOrdersForBuyer('buyer-1');

    expect(result.map((o) => o.id), ['o2', 'o1']);
  });

  test('OrderController.checkout clears cart only after Firestore success',
      () async {
    final fake = _FakeBuyerFirestore()
      ..shops['s1'] = _shop('s1', 'Toko Kopi')
      ..products['p1'] = _product(
        id: 'p1',
        shopId: 's1',
        price: 45000,
        stock: 10,
      );
    final sql = _FakeSql()
      ..cart = [
        {'productId': 'p1', 'shopId': 's1', 'quantity': 1, 'price': 45000},
      ];
    final order = _orderController(sql, fake);

    final ids = await order.checkout(
      const UserModel(id: 'buyer-1', name: 'B', email: 'b@x.id', role: 'buyer'),
    );

    expect(ids, hasLength(1));
    expect(sql.cleared, isTrue);
    expect(fake.orders.values.single.status, 'diproses');
  });
}

OrderController _orderController(_FakeSql sql, _FakeBuyerFirestore fake) =>
    OrderController(sql: sql, firestore: fake);

ShopModel _shop(String id, String name) => ShopModel(
  id: id,
  name: name,
  category: 'kuliner',
  address: 'Jl. Raya Banten',
  lat: -6.24,
  lng: 105.95,
);

ProductModel _product({
  required String id,
  required String shopId,
  String name = 'Produk',
  int price = 45000,
  required int stock,
  String category = 'kuliner',
  bool isActive = true,
}) => ProductModel(
  id: id,
  shopId: shopId,
  name: name,
  price: price,
  stock: stock,
  category: category,
  isActive: isActive,
);

OrderModel _order({
  required String id,
  required String buyerUid,
  required DateTime createdAt,
}) => OrderModel(
  id: id,
  shopId: 's1',
  shopName: 'Toko Kopi',
  buyerUid: buyerUid,
  items: const [],
  total: 45000,
  status: 'diproses',
  createdAt: createdAt,
);

class _FakeBuyerFirestore extends BuyerFirestoreService {
  final Map<String, ShopModel> shops = {};
  final Map<String, ProductModel> products = {};
  final Map<String, OrderModel> orders = {};
  int _seq = 0;

  @override
  Future<List<ShopModel>> fetchShops() async => shops.values.toList();

  @override
  Future<List<ProductModel>> fetchProducts() async =>
      products.values.where((p) => p.isActive).toList();

  @override
  Future<List<ProductModel>> fetchShopProducts(String shopId) async =>
      products.values
          .where((p) => p.shopId == shopId && p.isActive)
          .toList();

  @override
  Future<List<OrderModel>> fetchOrdersForBuyer(String buyerUid) async {
    final list = orders.values.where((o) => o.buyerUid == buyerUid).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<List<String>> placeOrder({
    required String buyerUid,
    required List<Map<String, dynamic>> cartItems,
    required Map<String, ShopModel> shopsById,
  }) async {
    // Validasi guard yang sama dengan service asli.
    final remote = <String, ProductModel>{};
    for (final item in cartItems) {
      final productId = item['productId'] as String;
      final product = products[productId];
      if (product == null ||
          !product.isActive ||
          product.stock < (item['quantity'] as num).toInt() ||
          product.price != (item['price'] as num).toInt()) {
        throw StateError('Stok atau harga produk berubah.');
      }
      remote[productId] = product;
    }

    final stores = <String, List<Map<String, dynamic>>>{};
    for (final item in cartItems) {
      stores
          .putIfAbsent(item['shopId'] as String, () => [])
          .add(item);
    }
    final ids = <String>[];
    final now = DateTime.now();
    for (final entry in stores.entries) {
      final items = entry.value
          .map(
            (item) => OrderItem.fromMap({
              'productId': item['productId'],
              'name': remote[item['productId'] as String]!.name,
              'price': (item['price'] as num).toInt(),
              'quantity': (item['quantity'] as num).toInt(),
            }),
          )
          .toList();
      final id = 'order-${_seq++}';
      orders[id] = OrderModel(
        id: id,
        shopId: entry.key,
        shopName: shopsById[entry.key]?.name ?? entry.key,
        buyerUid: buyerUid,
        items: items,
        total: items.fold<int>(0, (sum, i) => sum + i.subtotal),
        status: 'diproses',
        createdAt: now,
      );
      ids.add(id);
    }
    for (final item in cartItems) {
      final productId = item['productId'] as String;
      final p = products[productId]!;
      products[productId] = ProductModel(
        id: p.id,
        shopId: p.shopId,
        name: p.name,
        price: p.price,
        stock: p.stock - (item['quantity'] as num).toInt(),
        category: p.category,
        description: p.description,
        imagePath: p.imagePath,
        isActive: p.isActive,
      );
    }
    return ids;
  }
}

class _FakeSql extends SQLiteService {
  List<Map<String, dynamic>> cart = [];
  bool cleared = false;

  @override
  Future<List<Map<String, dynamic>>> fetchCart() async => cart;

  @override
  Future<void> clearCart() async {
    cleared = true;
    cart = [];
  }

  @override
  Future<void> upsertShop(Map<String, dynamic> shop) async {}

  @override
  Future<void> upsertProduct(Map<String, dynamic> data) async {}
}
