class ProductModel {
  final String id;
  final String shopId;
  final String name;
  final int price; // Rp, integer
  final int stock;
  final String category;
  final String description;
  final String? imagePath; // local path for demo
  final bool isActive;

  const ProductModel({
    required this.id,
    required this.shopId,
    required this.name,
    required this.price,
    required this.stock,
    required this.category,
    this.description = '',
    this.imagePath,
    this.isActive = true,
  });

  int get totalIfQty => price;

  factory ProductModel.demo(int i) {
    const names = [
      'Kopi Pandeglang Premium 250gr',
      'Bakso Cilegon (isi 10)',
      'Batik Ciomas Motif Klasik',
      'Sambal Lebak Bawang 200ml',
      'Terasi Tanjung Lesung',
    ];
    const prices = [45000, 30000, 150000, 25000, 50000];
    const stocks = [20, 15, 5, 30, 12];
    const cats = ['kuliner', 'kuliner', 'fashion', 'kuliner', 'kuliner'];
    return ProductModel(
      id: 'prod-demo-$i',
      shopId: 'shop-demo-${i % 5}',
      name: names[i % names.length],
      price: prices[i % prices.length],
      stock: stocks[i % stocks.length],
      category: cats[i % cats.length],
      description: 'Produk demo $i — contoh untuk katalog.',
      isActive: true,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'shopId': shopId,
    'name': name,
    'price': price,
    'stock': stock,
    'category': category,
    'description': description,
    'imagePath': imagePath,
    'isActive': isActive ? 1 : 0,
  };

  Map<String, dynamic> toFirestoreMap({String? ownerUid}) => {
    'id': id,
    'shopId': shopId,
    'ownerUid': ?ownerUid,
    'name': name,
    'price': price,
    'stock': stock,
    'category': category,
    'description': description,
    'imagePath': imagePath,
    'isActive': isActive,
  };

  factory ProductModel.fromMap(Map<String, dynamic> m, {String? docId}) =>
      ProductModel(
        id: (m['id'] as String?) ?? docId ?? '',
        shopId: m['shopId'] as String,
        name: m['name'] as String,
        price: (m['price'] as num).toInt(),
        stock: (m['stock'] as num).toInt(),
        category: m['category'] as String,
        description: m['description'] as String? ?? '',
        imagePath: m['imagePath'] as String?,
        isActive: switch (m['isActive']) {
          final bool active => active,
          final num active => active == 1,
          _ => true,
        },
      );
  static String formatRupiah(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(s[i]);
    }
    return 'Rp$buffer';
  }
}
