class ProductModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  final String sellerName;
  final double latitude;
  final double longitude;

  ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.sellerName,
    required this.latitude,
    required this.longitude,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map, String docId) {
    return ProductModel(
      id: docId,
      name: map['name'] ?? '',
      category: map['category'] ?? 'Umum',
      price: (map['price'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      sellerName: map['sellerName'] ?? 'UMKM Banten',
      latitude: (map['latitude'] ?? -6.1200).toDouble(),
      longitude: (map['longitude'] ?? 106.1503).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'imageUrl': imageUrl,
      'sellerName': sellerName,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}