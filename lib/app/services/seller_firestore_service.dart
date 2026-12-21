import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/shop_model.dart';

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

  Future<ShopModel?> fetchOwnedShop(String ownerUid) async {
    final snapshot = await _shops
        .where('ownerUid', isEqualTo: ownerUid)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return ShopModel.fromMap(doc.data(), docId: doc.id);
  }

  Future<void> upsertShop(ShopModel shop) async {
    await _shops.doc(shop.id).set({
      ...shop.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<List<ProductModel>> fetchShopProducts(String shopId) async {
    final snapshot = await _products.where('shopId', isEqualTo: shopId).get();
    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  Future<Map<String, dynamic>?> fetchProductData(String productId) async {
    final doc = await _products.doc(productId).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    return {'id': doc.id, ...data};
  }

  Future<void> upsertProduct(
    ProductModel product, {
    required String ownerUid,
  }) async {
    await _products.doc(product.id).set({
      ...product.toFirestoreMap(ownerUid: ownerUid),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteProduct(String productId) async {
    await _products.doc(productId).delete();
  }

  Future<List<OrderModel>> fetchShopOrders(String shopId) async {
    final snapshot = await _orders.where('shopId', isEqualTo: shopId).get();
    final orders = snapshot.docs
        .map((doc) => OrderModel.fromMap(doc.data(), docId: doc.id))
        .toList();
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _orders.doc(orderId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
