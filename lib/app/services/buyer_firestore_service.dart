import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/shop_model.dart';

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

  Future<List<ShopModel>> fetchShops() async {
    final snapshot = await _shops.get();
    return snapshot.docs
        .map((doc) => ShopModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  Future<List<ProductModel>> fetchProducts() async {
    final snapshot = await _products.where('isActive', isEqualTo: true).get();
    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  Future<List<ProductModel>> fetchShopProducts(String shopId) async {
    final snapshot = await _products
        .where('shopId', isEqualTo: shopId)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  Future<List<OrderModel>> fetchOrdersForBuyer(String buyerUid) async {
    final snapshot = await _orders.where('buyerUid', isEqualTo: buyerUid).get();
    final orders = snapshot.docs
        .map((doc) => OrderModel.fromMap(doc.data(), docId: doc.id))
        .toList();
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  Future<List<String>> placeOrder({
    required String buyerUid,
    required List<Map<String, dynamic>> cartItems,
    required Map<String, ShopModel> shopsById,
  }) async {
    if (cartItems.isEmpty) return const [];

    final productIds = cartItems
        .map((item) => item['productId'] as String)
        .toSet();
    final quantities = <String, int>{};
    for (final item in cartItems) {
      final productId = item['productId'] as String;
      quantities[productId] =
          (quantities[productId] ?? 0) + (item['quantity'] as num).toInt();
    }

    final remote = <String, ProductModel>{};
    final stores = <String, List<Map<String, dynamic>>>{};
    for (final item in cartItems) {
      stores.putIfAbsent(item['shopId'] as String, () => []).add(item);
    }

    return _db.runTransaction<List<String>>((transaction) async {
      for (final productId in productIds) {
        final snapshot = await transaction.get(_products.doc(productId));
        if (!snapshot.exists || snapshot.data() == null) {
          throw StateError('Stok atau harga produk berubah.');
        }
        remote[productId] = ProductModel.fromMap(
          snapshot.data()!,
          docId: snapshot.id,
        );
      }

      for (final item in cartItems) {
        final productId = item['productId'] as String;
        final cartPrice = (item['price'] as num).toInt();
        final product = remote[productId]!;
        if (!product.isActive ||
            product.stock < quantities[productId]! ||
            product.price != cartPrice) {
          throw StateError('Stok atau harga produk berubah.');
        }
      }

      for (final productId in productIds) {
        transaction.update(_products.doc(productId), {
          'stock': remote[productId]!.stock - quantities[productId]!,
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
        transaction.set(ref, {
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

      return orderIds;
    });
  }
}
