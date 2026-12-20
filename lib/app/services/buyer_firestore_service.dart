import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/shop_model.dart';

/// Backend Firestore khusus Pembeli: katalog (toko + produk aktif),
/// checkout (satu dokumen `orders` per toko, status awal `diproses`),
/// dan riwayat pesanan milik pembeli.
///
/// Koleksi sama persis dengan sisi penjual (`SellerFirestoreService`):
/// `shops`, `products`, `orders` — supaya produk penjual langsung
/// terlihat pembeli dan pesanan pembeli langsung terlihat penjual.
class BuyerFirestoreService {
  BuyerFirestoreService({this.firestore});

  static const shopsCollection = 'shops';
  static const productsCollection = 'products';
  static const ordersCollection = 'orders';

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _shops =>
      _db.collection(shopsCollection);

  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection(productsCollection);

  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection(ordersCollection);

  /// Seluruh toko di Firestore untuk katalog.
  Future<List<ShopModel>> fetchShops() async {
    final snapshot = await _shops.get();
    return snapshot.docs
        .map((doc) => ShopModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  /// Seluruh produk aktif di Firestore untuk katalog.
  Future<List<ProductModel>> fetchProducts() async {
    final snapshot = await _products.where('isActive', isEqualTo: true).get();
    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  /// Produk aktif milik satu toko (halaman detail toko).
  Future<List<ProductModel>> fetchShopProducts(String shopId) async {
    final snapshot = await _products
        .where('shopId', isEqualTo: shopId)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  /// Riwayat pesanan milik [buyerUid], terbaru dulu (sort di Dart,
  /// pola yang sama dengan `SellerFirestoreService.fetchShopOrders`).
  Future<List<OrderModel>> fetchOrdersForBuyer(String buyerUid) async {
    final snapshot =
        await _orders.where('buyerUid', isEqualTo: buyerUid).get();
    final orders = snapshot.docs
        .map((doc) => OrderModel.fromMap(doc.data(), docId: doc.id))
        .toList();
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  /// Checkout: validasi stok/harga tiap item terhadap dokumen produk
  /// Firestore, lalu dalam satu `WriteBatch` kurangi stok dan buat satu
  /// dokumen order per toko dengan status awal `diproses`.
  ///
  /// Melempar [StateError] bila stok kurang atau harga berubah dari
  /// yang tersimpan di keranjang (pesan ditangkap `OrderController`).
  ///
  /// ponytail: cek stok/harga dilakukan dengan `get` sebelum batch —
  /// tidak atomik antar-pembeli. Upgrade path: Firestore transaction
  /// bila race antar-user jadi masalah nyata.
  Future<List<String>> placeOrder({
    required String buyerUid,
    required List<Map<String, dynamic>> cartItems,
    required Map<String, ShopModel> shopsById,
  }) async {
    if (cartItems.isEmpty) return const [];

    // Satu `get` per produk unik untuk validasi stok + harga terkini.
    final productIds = cartItems
        .map((item) => item['productId'] as String)
        .toSet();
    final remote = <String, ProductModel>{};
    for (final productId in productIds) {
      final doc = await _products.doc(productId).get();
      if (!doc.exists || doc.data() == null) {
        throw StateError('Stok atau harga produk berubah.');
      }
      remote[productId] =
          ProductModel.fromMap(doc.data()!, docId: doc.id);
    }

    final stores = <String, List<Map<String, dynamic>>>{};
    for (final item in cartItems) {
      final productId = item['productId'] as String;
      final quantity = (item['quantity'] as num).toInt();
      final cartPrice = (item['price'] as num).toInt();
      final product = remote[productId]!;
      if (!product.isActive ||
          product.stock < quantity ||
          product.price != cartPrice) {
        throw StateError('Stok atau harga produk berubah.');
      }
      stores
          .putIfAbsent(item['shopId'] as String, () => [])
          .add(item);
    }

    final batch = _db.batch();
    for (final productId in productIds) {
      final quantity = cartItems
          .where((item) => item['productId'] == productId)
          .fold<int>(
            0,
            (acc, item) => acc + (item['quantity'] as num).toInt(),
          );
      batch.update(_products.doc(productId), {
        'stock': remote[productId]!.stock - quantity,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    final orderIds = <String>[];
    for (final entry in stores.entries) {
      final shopId = entry.key;
      final ref = _orders.doc();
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
      batch.set(ref, {
        'shopId': shopId,
        'shopName': shopsById[shopId]?.name ?? shopId,
        'buyerUid': buyerUid,
        'items': items.map((e) => e.toMap()).toList(),
        'total': items.fold<int>(0, (acc, i) => acc + i.subtotal),
        'status': 'diproses',
        'createdAt': FieldValue.serverTimestamp(),
      });
      orderIds.add(ref.id);
    }

    await batch.commit();
    return orderIds;
  }
}
