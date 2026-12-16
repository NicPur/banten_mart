class OrderModel {
  final String id;
  final String userId;
  final String itemsSummary;
  final double totalPrice;
  final String address;
  final String status;
  final String createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.itemsSummary,
    required this.totalPrice,
    required this.address,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      itemsSummary: map['itemsSummary'] ?? '',
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      address: map['address'] ?? '',
      status: map['status'] ?? 'Diproses',
      createdAt: map['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'itemsSummary': itemsSummary,
      'totalPrice': totalPrice,
      'address': address,
      'status': status,
      'createdAt': createdAt,
    };
  }
}