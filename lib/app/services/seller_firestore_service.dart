import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/shop_model.dart';

/// Backend Firestore khusus Penjual untuk mengelola toko, produk UMKM,
/// dan pesanan masuk untuk tokonya.
class SellerFirestoreService {
  SellerFirestoreService({this.firestore});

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

  /// Mengambil toko milik [ownerUid], atau null jika penjual belum punya toko.
  Future<ShopModel?> fetchOwnedShop(String ownerUid) async {
    final snapshot = await _shops
        .where('ownerUid', isEqualTo: ownerUid)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return ShopModel.fromMap(doc.data(), docId: doc.id);
  }

  /// Menyimpan atau memperbarui profil toko di Firestore.
  Future<void> upsertShop(ShopModel shop) async {
    await _shops.doc(shop.id).set({
      ...shop.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Mengambil seluruh produk milik [shopId] (aktif maupun nonaktif).
  Future<List<ProductModel>> fetchShopProducts(String shopId) async {
    final snapshot = await _products.where('shopId', isEqualTo: shopId).get();
    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  /// Mengambil detail produk berdasarkan [productId] beserta data pemiliknya.
  Future<Map<String, dynamic>?> fetchProductData(String productId) async {
    final doc = await _products.doc(productId).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return {'id': doc.id, ...data};
  }

  /// Menyimpan atau memperbarui data produk (termasuk `imagePath` lokal) di Firestore.
  Future<void> upsertProduct(
    ProductModel product, {
    required String ownerUid,
  }) async {
    await _products.doc(product.id).set({
      ...product.toFirestoreMap(ownerUid: ownerUid),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Menghapus dokumen produk dari Firestore.
  Future<void> deleteProduct(String productId) async {
    await _products.doc(productId).delete();
  }

  /// Mengambil pesanan masuk untuk toko [shopId], diurutkan dari terbaru.
  Future<List<OrderModel>> fetchShopOrders(String shopId) async {
    final snapshot = await _orders.where('shopId', isEqualTo: shopId).get();
    final orders = snapshot.docs
        .map((doc) => OrderModel.fromMap(doc.data(), docId: doc.id))
        .toList();
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  /// Memperbarui status pesanan masuk (mis. `diproses`, `siap_diambil`, `selesai`).
  Future<void> updateOrderStatus(String orderId, String status) async {
    await _orders.doc(orderId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
