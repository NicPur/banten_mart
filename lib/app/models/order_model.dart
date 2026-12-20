import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String productId;
  final String name;
  final int price;
  final int quantity;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  int get subtotal => price * quantity;

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'name': name,
    'price': price,
    'quantity': quantity,
  };

  factory OrderItem.fromMap(Map<String, dynamic> m) => OrderItem(
    productId: m['productId'] as String,
    name: m['name'] as String,
    price: (m['price'] as num).toInt(),
    quantity: (m['quantity'] as num).toInt(),
  );
}

class OrderModel {
  final String id;
  final String shopId;
  final String shopName;
  final String buyerUid;
  final List<OrderItem> items;
  final int total;
  final String status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.buyerUid,
    required this.items,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'shopId': shopId,
    'shopName': shopName,
    'buyerUid': buyerUid,
    'items': items.map((e) => e.toMap()).toList(),
    'total': total,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
  };

  factory OrderModel.fromMap(Map<String, dynamic> m, {String? docId}) {
    final itemsRaw = m['items'];
    final items = itemsRaw is String
        ? (jsonDecode(itemsRaw) as List)
              .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e)))
              .toList()
        : (itemsRaw as List? ?? const [])
              .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e)))
              .toList();
    return OrderModel(
      id: (m['id'] as String?) ?? docId ?? '',
      shopId: m['shopId'] as String,
      shopName: m['shopName'] as String? ?? '',
      buyerUid: m['buyerUid'] as String? ?? '',
      items: items,
      total: (m['total'] as num).toInt(),
      status: m['status'] as String? ?? 'diproses',
      createdAt: _parseCreatedAt(m['createdAt']),
    );
  }

  static DateTime _parseCreatedAt(Object? raw) => switch (raw) {
    final Timestamp ts => ts.toDate(),
    final DateTime dt => dt,
    final String s => DateTime.tryParse(s) ?? DateTime.now(),
    _ => DateTime.now(),
  };
}
