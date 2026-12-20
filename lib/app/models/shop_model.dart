class ShopModel {
  final String id;
  final String name;
  final String category;
  final String address;
  final double lat;
  final double lng;
  final String? ownerUid;
  final String description;

  const ShopModel({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.lat,
    required this.lng,
    this.ownerUid,
    this.description = '',
  });

  factory ShopModel.demo(int i) {
    const names = [
      'Kopi Pandeglang',
      'Bakso Cilegon 90',
      'Batik Ciomas',
      'Sambal Lebak',
      'Terasi Tanjung Lesung',
    ];
    const cats = ['kuliner', 'kuliner', 'kerajinan', 'kuliner', 'kuliner'];
    const addrs = [
      'Jl. Raya Pandeglang No. 12, Pandeglang, Banten',
      'Jl. Soekarno-Hatta No. 90, Cilegon, Banten',
      'Jl. Ciomas Raya No. 5, Bogor - Banten',
      'Jl. Raya Rangkasbitung No. 3, Lebak, Banten',
      'Kawasan Pantai Tanjung Lesung, Pandeglang, Banten',
    ];
    return ShopModel(
      id: 'shop-demo-$i',
      name: names[i % names.length],
      category: cats[i % cats.length],
      address: addrs[i % addrs.length],
      lat: -6.2400 + i * 0.05,
      lng: 105.9500 + i * 0.03,
      ownerUid: i == 1 ? 'demo-seller' : 'demo-seller-$i',
      description: 'Toko demo $i — data contoh untuk demo, bukan toko asli.',
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'category': category,
    'address': address,
    'lat': lat,
    'lng': lng,
    'ownerUid': ownerUid,
    'description': description,
  };

  factory ShopModel.fromMap(Map<String, dynamic> m, {String? docId}) =>
      ShopModel(
        id: (m['id'] as String?) ?? docId ?? '',
        name: m['name'] as String,
        category: m['category'] as String,
        address: m['address'] as String,
        lat: (m['lat'] as num).toDouble(),
        lng: (m['lng'] as num).toDouble(),
        ownerUid: m['ownerUid'] as String?,
        description: m['description'] as String? ?? '',
      );
}
