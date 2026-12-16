class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // 'buyer' | 'seller'

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory UserModel.demoBuyer() => const UserModel(
    id: 'demo-buyer',
    name: 'Budi Pembeli',
    email: 'budi@demo.id',
    role: 'buyer',
  );

  factory UserModel.demoSeller() => const UserModel(
    id: 'demo-seller',
    name: 'Siti Penjual',
    email: 'siti@demo.id',
    role: 'seller',
  );

  bool get isSeller => role == 'seller';
  bool get isBuyer => role == 'buyer';
}
