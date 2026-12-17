import 'package:get_storage/get_storage.dart';

import '../models/user_model.dart';

class AuthService {
  final _box = GetStorage();
  static const _accountsKey = 'demo_accounts';

  Map<String, dynamic> get _accounts =>
      Map<String, dynamic>.from(_box.read<Map>(_accountsKey) ?? {});

  UserModel? authenticate(String email, String password) =>
      password.isEmpty ? null : _findByEmail(email.trim().toLowerCase());

  UserModel? _findByEmail(String email) {
    if (email == UserModel.demoBuyer().email) return UserModel.demoBuyer();
    if (email == UserModel.demoSeller().email) return UserModel.demoSeller();
    final account = _accounts[email] as Map?;
    return account == null ? null : _fromAccount(email, account);
  }

  UserModel? findByUid(String id) {
    if (id == UserModel.demoBuyer().id) return UserModel.demoBuyer();
    if (id == UserModel.demoSeller().id) return UserModel.demoSeller();
    for (final entry in _accounts.entries) {
      final data = entry.value as Map;
      if (data['id'] == id) return _fromAccount(entry.key, data);
    }
    return null;
  }

  Future<UserModel?> register(String name, String email, String role) async {
    final normalized = email.trim().toLowerCase();
    if (name.trim().isEmpty ||
        normalized.isEmpty ||
        (role != 'buyer' && role != 'seller') ||
        _findByEmail(normalized) != null) {
      return null;
    }
    final account = {
      'id': 'user-$normalized',
      'name': name.trim(),
      'role': role,
    };
    await _box.write(_accountsKey, {..._accounts, normalized: account});
    return _fromAccount(normalized, account);
  }

  UserModel _fromAccount(String email, Map account) => UserModel(
    id: account['id'] as String,
    name: account['name'] as String,
    email: email,
    role: account['role'] as String,
  );
}
