import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:banten_mart/app/controllers/auth_controller.dart';
import 'package:banten_mart/app/models/user_model.dart';
import 'package:banten_mart/app/services/auth_service.dart';

void main() {
  setUp(() => Get.testMode = true);
  tearDown(() {
    Get.reset();
    Get.testMode = false;
  });

  test('AuthService.mapAuthError maps FirebaseAuthException codes', () {
    expect(
      AuthService.mapAuthError(
        FirebaseAuthException(code: 'email-already-in-use'),
      ),
      contains('Email sudah terdaftar'),
    );
    expect(
      AuthService.mapAuthError(FirebaseAuthException(code: 'weak-password')),
      contains('minimal 6 karakter'),
    );
    expect(
      AuthService.mapAuthError(
        FirebaseAuthException(code: 'invalid-credential'),
      ),
      contains('Email atau kata sandi salah'),
    );
  });

  test('AuthController supports Firebase register, login, restore, and logout', () async {
    final fakeService = _FakeAuthService();
    final fakeStorage = _FakeStorage();
    final auth = AuthController(
      authService: fakeService,
      storage: fakeStorage,
    );

    final registered = await auth.register(
      name: 'Nico Penjual',
      email: 'nico@banten.id',
      password: 'password123',
      role: 'seller',
    );
    expect(registered, isTrue);
    expect(auth.user.value?.id, 'uid-nico@banten.id');
    expect(auth.isSeller, isTrue);

    // Simulasi restart aplikasi: controller baru memulihkan sesi dari storage.
    final restoredController = AuthController(
      authService: fakeService,
      storage: fakeStorage,
    );
    final restored = restoredController.restoreSession();
    expect(restored?.id, 'uid-nico@banten.id');
    expect(restored?.name, 'Nico Penjual');
    expect(restored?.email, 'nico@banten.id');
    expect(restored?.isSeller, isTrue);

    // Checkout hanya boleh akun pembeli.
    await auth.logout();
    expect(auth.user.value, isNull);
    expect(fakeService.signedOut, isTrue);

    final sellerAtCheckout = await auth.login(
      'nico@banten.id',
      'password123',
      buyerOnly: true,
    );
    expect(sellerAtCheckout, isFalse);
    expect(auth.authError.value, contains('pembeli'));

    // Login normal berhasil.
    final loggedIn = await auth.login('nico@banten.id', 'password123');
    expect(loggedIn, isTrue);
    expect(auth.user.value?.id, 'uid-nico@banten.id');
  });

  test('AuthController preserves demo quick login and maps Firebase errors', () async {
    final fakeService = _FakeAuthService()
      ..nextError = FirebaseAuthException(code: 'wrong-password');
    final fakeStorage = _FakeStorage();
    final auth = AuthController(
      authService: fakeService,
      storage: fakeStorage,
    );

    expect(await auth.login('siti@demo.id', 'demo'), isTrue);
    expect(auth.user.value?.id, 'demo-seller');
    expect(auth.isSeller, isTrue);

    await auth.logout();
    expect(await auth.login('lain@banten.id', 'salah123'), isFalse);
    expect(auth.authError.value, 'Email atau kata sandi salah.');
  });
}

class _FakeAuthService extends AuthService {
  final Map<String, UserModel> _users = {};
  FirebaseAuthException? nextError;
  bool signedOut = false;

  @override
  Future<UserModel> registerWithEmail({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    if (nextError != null) throw nextError!;
    final normalized = email.trim().toLowerCase();
    final user = UserModel(
      id: 'uid-$normalized',
      name: name,
      email: normalized,
      role: role,
    );
    _users[normalized] = user;
    return user;
  }

  @override
  Future<UserModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    if (nextError != null) throw nextError!;
    final normalized = email.trim().toLowerCase();
    final found = _users[normalized];
    if (found == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    return found;
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
  }
}

class _FakeStorage extends Fake implements GetStorage {
  final Map<String, dynamic> _data = {};

  @override
  T? read<T>(String key) => _data[key] as T?;

  @override
  Future<void> write(String key, dynamic value) async {
    _data[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _data.remove(key);
  }
}
