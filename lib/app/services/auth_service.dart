/// Demo auth service.
///
/// ponytail: local demo accounts only, no real passwords. Swappable for
/// Firebase Auth (email/password + Google) in next phase.
class AuthService {
  static const demoBuyerUid = 'demo-buyer';
  static const demoSellerUid = 'demo-seller';

  // Simple demo credential check: email + any non-empty "password"
  static const demoAccounts = {
    'budi@demo.id': 'demo-buyer',
    'siti@demo.id': 'demo-seller',
  };

  String? authenticate(String email, String password) {
    if (email.isEmpty || password.isEmpty) return null;
    final uid = demoAccounts[email.trim().toLowerCase()];
    if (uid == null) return null;
    return uid;
  }

  String? register(String name, String email, String role) {
    if (name.isEmpty ||
        email.isEmpty ||
        (role != 'buyer' && role != 'seller')) {
      return null;
    }
    // ponytail: demo registration just assigns a uid; no persistence beyond GetStorage.
    final uid = 'user-${email.hashCode.abs() & 0x7fffffff}';
    return uid;
  }
}
