import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:banten_mart/app/controllers/seller_controller.dart';
import 'package:banten_mart/app/models/order_model.dart';
import 'package:banten_mart/app/models/product_model.dart';
import 'package:banten_mart/app/models/shop_model.dart';
import 'package:banten_mart/app/models/user_model.dart';
import 'package:banten_mart/app/services/seller_firestore_service.dart';
import 'package:banten_mart/app/services/sqlite_service.dart';
import 'package:banten_mart/app/views/pages/seller_orders_page.dart';

const _seller = UserModel(
  id: 'demo-seller',
  name: 'Siti Penjual',
  email: 'siti@mail.id',
  role: 'seller',
);
const _buyer = UserModel(
  id: 'demo-buyer',
  name: 'Budi Pembeli',
  email: 'budi@mail.id',
  role: 'buyer',
);

void main() {
  tearDown(Get.reset);

  test('ProductModel and ShopModel support Firestore and SQLite maps', () {
    const product = ProductModel(
      id: 'prod-1',
      shopId: 'shop-1',
      name: 'Emping Menes',
      price: 35000,
      stock: 15,
      category: 'kuliner',
      description: 'Emping asli Banten',
      imagePath: '/data/user/0/app/emping.jpg',
      isActive: true,
    );

    final firestoreMap = product.toFirestoreMap(ownerUid: 'seller-1');
    expect(firestoreMap['isActive'], isTrue);
    expect(firestoreMap['ownerUid'], 'seller-1');
    expect(firestoreMap['imagePath'], '/data/user/0/app/emping.jpg');

    final fromFirestore = ProductModel.fromMap(
      {...firestoreMap}..remove('id'),
      docId: 'prod-1',
    );
    expect(fromFirestore.id, 'prod-1');
    expect(fromFirestore.isActive, isTrue);
    expect(fromFirestore.imagePath, '/data/user/0/app/emping.jpg');

    final fromSqlite = ProductModel.fromMap(product.toMap());
    expect(fromSqlite.isActive, isTrue);
    expect(fromSqlite.price, 35000);

    final shop = ShopModel.fromMap({
      'name': 'Toko Menes',
      'category': 'kuliner',
      'address': 'Jl. Raya Menes',
      'lat': -6.37,
      'lng': 105.92,
      'ownerUid': 'seller-1',
    }, docId: 'shop-1');
    expect(shop.id, 'shop-1');
    expect(shop.ownerUid, 'seller-1');
  });

  test('OrderModel supports Firestore Timestamp and docId fallback', () {
    final ts = Timestamp.fromDate(DateTime.utc(2026, 12, 17, 10, 30));
    final order = OrderModel.fromMap({
      'shopId': 'shop-demo-seller',
      'shopName': 'Toko Batik Siti',
      'buyerUid': 'buyer-123',
      'items': [
        {
          'productId': 'prod-1',
          'name': 'Batik Banten',
          'price': 120000,
          'quantity': 2,
        },
      ],
      'total': 240000,
      'status': 'diproses',
      'createdAt': ts,
    }, docId: 'ord-99');

    expect(order.id, 'ord-99');
    expect(order.total, 240000);
    expect(order.status, 'diproses');
    expect(order.items.single.subtotal, 240000);
    expect(order.createdAt, ts.toDate());
  });

  test('SellerController creates shop, manages products, and loads incoming orders', () async {
    final fakeFirestore = _FakeSellerFirestore();
    final fakeSql = _FakeSql();
    UserModel? activeUser = _seller;

    final seller = SellerController(
      firestore: fakeFirestore,
      sql: fakeSql,
      currentOwner: () => activeUser,
    );

    await seller.load();
    expect(seller.shop.value, isNull);
    expect(seller.products, isEmpty);
    expect(seller.orders, isEmpty);

    final shopSaved = await seller.saveShop(
      name: 'Toko Batik Siti',
      category: 'fashion',
      address: 'Jl. Ciomas No. 10',
      lat: -6.12,
      lng: 106.15,
    );
    expect(shopSaved, isTrue);
    expect(seller.shop.value?.id, 'shop-demo-seller');
    expect(seller.shop.value?.name, 'Toko Batik Siti');
    expect(fakeSql.upsertedShops, 1);

    const prod = ProductModel(
      id: 'prod-local-1',
      shopId: 'shop-demo-seller',
      name: 'Batik Banten',
      price: 120000,
      stock: 8,
      category: 'fashion',
      imagePath: '/storage/emulated/0/batik.jpg',
    );
    expect(await seller.saveProduct(prod), isTrue);
    expect(seller.products.length, 1);
    expect(seller.products.single.imagePath, '/storage/emulated/0/batik.jpg');
    expect(fakeFirestore.productOwners['prod-local-1'], 'demo-seller');

    expect(await seller.toggleActive(seller.products.single), isTrue);
    expect(seller.products.single.isActive, isFalse);

    // Simulasi pesanan masuk dari pembeli ke toko penjual.
    fakeFirestore.orders['ord-1'] = OrderModel(
      id: 'ord-1',
      shopId: 'shop-demo-seller',
      shopName: 'Toko Batik Siti',
      buyerUid: 'demo-buyer',
      items: const [
        OrderItem(
          productId: 'prod-local-1',
          name: 'Batik Banten',
          price: 120000,
          quantity: 1,
        ),
      ],
      total: 120000,
      status: 'diproses',
      createdAt: DateTime(2026, 12, 17, 12, 0),
    );
    await seller.loadOrders();
    expect(seller.orders.length, 1);
    expect(seller.orders.single.status, 'diproses');

    expect(
      await seller.updateOrderStatus(seller.orders.single, 'siap_diambil'),
      isTrue,
    );
    expect(seller.orders.single.status, 'siap_diambil');

    expect(await seller.deleteProduct(seller.products.single), isTrue);
    expect(seller.products, isEmpty);
    expect(fakeSql.deletedProducts, ['prod-local-1']);
  });

  test('SellerController rejects buyer or cross-shop mutations', () async {
    final fakeFirestore = _FakeSellerFirestore();
    final fakeSql = _FakeSql();
    UserModel? activeUser = _buyer;

    final seller = SellerController(
      firestore: fakeFirestore,
      sql: fakeSql,
      currentOwner: () => activeUser,
    );

    expect(
      await seller.saveShop(
        name: 'Toko Buyer',
        category: 'kuliner',
        address: 'Alamat',
        lat: -6.1,
        lng: 106.1,
      ),
      isFalse,
    );

    activeUser = _seller;
    await seller.saveShop(
      name: 'Toko Siti',
      category: 'kuliner',
      address: 'Alamat',
      lat: -6.1,
      lng: 106.1,
    );

    const foreignProduct = ProductModel(
      id: 'prod-other',
      shopId: 'shop-other-seller',
      name: 'Produk Orang',
      price: 10000,
      stock: 5,
      category: 'kuliner',
    );
    expect(await seller.saveProduct(foreignProduct), isFalse);

    final foreignOrder = OrderModel(
      id: 'ord-other',
      shopId: 'shop-other-seller',
      shopName: 'Toko Lain',
      buyerUid: 'demo-buyer',
      items: const [],
      total: 10000,
      status: 'diproses',
      createdAt: DateTime(2026, 12, 17),
    );
    expect(await seller.updateOrderStatus(foreignOrder, 'selesai'), isFalse);
  });

  testWidgets('SellerOrdersPage displays incoming orders and updates status', (
    tester,
  ) async {
    final fakeFirestore = _FakeSellerFirestore();
    final seller = SellerController(
      firestore: fakeFirestore,
      sql: _FakeSql(),
      currentOwner: () => _seller,
    );
    fakeFirestore.shops['shop-demo-seller'] = ShopModel(
      id: 'shop-demo-seller',
      name: 'Toko Siti',
      category: 'kuliner',
      address: 'Jl. Serang',
      lat: -6.12,
      lng: 106.15,
      ownerUid: 'demo-seller',
    );
    fakeFirestore.orders['ord-1'] = OrderModel(
      id: 'ord-1',
      shopId: 'shop-demo-seller',
      shopName: 'Toko Siti',
      buyerUid: 'buyer-1',
      items: const [
        OrderItem(
          productId: 'prod-1',
          name: 'Kopi Pandeglang',
          price: 45000,
          quantity: 2,
        ),
      ],
      total: 90000,
      status: 'diproses',
      createdAt: DateTime(2026, 12, 17, 14, 0),
    );
    Get.put<SellerController>(seller);
    await seller.load();

    await tester.pumpWidget(const GetMaterialApp(home: SellerOrdersPage()));
    await tester.pumpAndSettle();

    expect(find.text('Pesanan Masuk'), findsOneWidget);
    expect(find.text('Kopi Pandeglang'), findsOneWidget);
    expect(find.text('2 item • Rp90.000'), findsOneWidget);
    expect(find.text('Diproses'), findsOneWidget);

    await tester.tap(find.text('Kopi Pandeglang'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan #ord-1'), findsOneWidget);

    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(fakeFirestore.orders['ord-1']?.status, 'selesai');
  });
}

class _FakeSellerFirestore extends SellerFirestoreService {
  final Map<String, ShopModel> shops = {};
  final Map<String, ProductModel> products = {};
  final Map<String, String> productOwners = {};
  final Map<String, OrderModel> orders = {};

  @override
  Future<ShopModel?> fetchOwnedShop(String ownerUid) async {
    for (final s in shops.values) {
      if (s.ownerUid == ownerUid) return s;
    }
    return null;
  }

  @override
  Future<void> upsertShop(ShopModel shop) async {
    shops[shop.id] = shop;
  }

  @override
  Future<List<ProductModel>> fetchShopProducts(String shopId) async =>
      products.values.where((p) => p.shopId == shopId).toList();

  @override
  Future<Map<String, dynamic>?> fetchProductData(String productId) async {
    final p = products[productId];
    if (p == null) return null;
    return p.toFirestoreMap(ownerUid: productOwners[productId]);
  }

  @override
  Future<void> upsertProduct(
    ProductModel product, {
    required String ownerUid,
  }) async {
    products[product.id] = product;
    productOwners[product.id] = ownerUid;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    products.remove(productId);
    productOwners.remove(productId);
  }

  @override
  Future<List<OrderModel>> fetchShopOrders(String shopId) async {
    final list = orders.values.where((o) => o.shopId == shopId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<void> updateOrderStatus(String orderId, String status) async {
    final existing = orders[orderId];
    if (existing == null) return;
    orders[orderId] = OrderModel(
      id: existing.id,
      shopId: existing.shopId,
      shopName: existing.shopName,
      buyerUid: existing.buyerUid,
      items: existing.items,
      total: existing.total,
      status: status,
      createdAt: existing.createdAt,
    );
  }
}

class _FakeSql extends SQLiteService {
  int upsertedShops = 0;
  final List<String> deletedProducts = [];

  @override
  Future<void> upsertShop(Map<String, dynamic> shop) async {
    upsertedShops++;
  }

  @override
  Future<void> upsertProduct(Map<String, dynamic> data) async {}

  @override
  Future<void> deleteProduct(String id) async {
    deletedProducts.add(id);
  }
}
