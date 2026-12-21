import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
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
    final restored = await restoredController.restoreSession();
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

  test('AuthController maps Firebase login errors', () async {
    final fakeService = _FakeAuthService()
      ..nextError = FirebaseAuthException(code: 'wrong-password');
    final auth = AuthController(
      authService: fakeService,
      storage: _FakeStorage(),
    );

    expect(await auth.login('lain@banten.id', 'salah123'), isFalse);
    expect(auth.authError.value, 'Email atau kata sandi salah.');

    fakeService.nextError = null;
    await fakeService.registerWithEmail(
      name: 'Siti',
      email: 'siti@banten.id',
      password: 'password123',
      role: 'seller',
    );
    expect(await auth.login('siti@banten.id', 'password123'), isTrue);
    expect(auth.isSeller, isTrue);
  });

  test('Google: akun baru memakai peran pilihan, akun lama memakai tersimpan tanpa dialog', () async {
    final fakeService = _FakeAuthService();
    final auth = AuthController(
      authService: fakeService,
      storage: _FakeStorage(),
    );

    // Akun baru: callback dipanggil, peran dari callback menang.
    var callbackCalls = 0;
    expect(
      await auth.loginWithGoogle(
        pickRoleForNewAccount: () async {
          callbackCalls++;
          return 'seller';
        },
      ),
      isTrue,
    );
    expect(auth.user.value?.role, 'seller');
    expect(callbackCalls, 1);
    await auth.logout();

    // Akun lama: callback TIDAK dipanggil, peran tersimpan menang.
    fakeService.googleUser = _googleUser(role: 'seller');
    callbackCalls = 0;
    expect(
      await auth.loginWithGoogle(
        pickRoleForNewAccount: () async {
          callbackCalls++;
          return 'buyer';
        },
      ),
      isTrue,
    );
    expect(auth.user.value?.role, 'seller');
    expect(callbackCalls, 0);
    await auth.logout();

    // Checkout-flow: penjual dari Google ditolak.
    expect(
      await auth.loginWithGoogle(
        pickRoleForNewAccount: () async => 'seller',
        buyerOnly: true,
      ),
      isFalse,
    );
    expect(auth.authError.value, contains('pembeli'));
  });

  test('Google: cancel diam-diam (tanpa snackbar), error lain ditampilkan', () async {
    final fakeService = _FakeAuthService();
    final auth = AuthController(
      authService: fakeService,
      storage: _FakeStorage(),
    );

    fakeService.nextGoogleError = GoogleSignInException(
      code: GoogleSignInExceptionCode.canceled,
      description: 'user cancelled',
    );
    expect(
      await auth.loginWithGoogle(pickRoleForNewAccount: () async => 'buyer'),
      isFalse,
    );
    expect(auth.authError.value, isNull);

    // Batal di dialog pilih peran akun baru juga diam-diam.
    expect(
      await auth.loginWithGoogle(pickRoleForNewAccount: () async => null),
      isFalse,
    );
    expect(auth.authError.value, isNull);

    fakeService.nextGoogleError = GoogleSignInException(
      code: GoogleSignInExceptionCode.unknownError,
      description: 'boom',
    );
    expect(
      await auth.loginWithGoogle(pickRoleForNewAccount: () async => 'buyer'),
      isFalse,
    );
    expect(auth.authError.value, contains('Google'));
  });

  test('Password: akun Google membuat password pertama, lalu bisa ganti', () async {
    final fakeService = _FakeAuthService()..googleUser = _googleUser(role: 'buyer');
    final auth = AuthController(
      authService: fakeService,
      storage: _FakeStorage(),
    );

    // Login Google: belum punya password.
    expect(
      await auth.loginWithGoogle(pickRoleForNewAccount: () async => 'buyer'),
      isTrue,
    );
    expect(auth.hasPassword.value, isFalse);

    // Password terlalu pendek ditolak di controller.
    expect(await auth.createPassword('123'), isFalse);
    expect(auth.authError.value, contains('6 karakter'));

    // Buat password pertama berhasil.
    expect(await auth.createPassword('rahasia1'), isTrue);
    expect(auth.hasPassword.value, isTrue);

    // Ganti dengan password lama yang salah ditolak.
    fakeService.nextChangeError = FirebaseAuthException(
      code: 'wrong-password',
    );
    expect(
      await auth.changePassword(
        currentPassword: 'salah123',
        newPassword: 'baru1234',
      ),
      isFalse,
    );
    expect(auth.authError.value, contains('salah'));

    // Ganti denganBenar berhasil.
    fakeService.nextChangeError = null;
    expect(
      await auth.changePassword(
        currentPassword: 'rahasia1',
        newPassword: 'baru1234',
      ),
      isTrue,
    );
  });
}

UserModel _googleUser({required String role}) => UserModel(
  id: 'google-uid',
  name: 'Google User',
  email: 'google@mail.com',
  role: role,
);

class _FakeAuthService extends AuthService {
  final Map<String, UserModel> _users = {};
  FirebaseAuthException? nextError;
  GoogleSignInException? nextGoogleError;
  FirebaseAuthException? nextChangeError;
  UserModel? googleUser;
  bool signedOut = false;
  bool _hasPassword = false;

  @override
  bool get hasPasswordProvider => _hasPassword;

  @override
  Future<void> createPassword(String newPassword) async {
    _hasPassword = true;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (nextChangeError != null) throw nextChangeError!;
  }

  @override
  Future<String?> currentFirebaseUid() async {
    // Sesi Google/registrasi aktif dianggap valid di test.
    final active = _users.values.lastOrNull ?? googleUser;
    return active?.id;
  }

  @override
  Future<UserModel> signInWithGoogle({
    required Future<String?> Function() pickRoleForNewAccount,
  }) async {
    if (nextGoogleError != null) throw nextGoogleError!;
    final existing = googleUser;
    if (existing != null) return existing; // peran tersimpan menang
    final picked = await pickRoleForNewAccount();
    if (picked == null) {
      throw FirebaseAuthException(
        code: 'sign-in-cancelled',
        message: 'Pendaftaran dibatalkan.',
      );
    }
    final user = UserModel(
      id: 'google-uid',
      name: 'Google User',
      email: 'google@mail.com',
      role: picked == 'seller' ? 'seller' : 'buyer',
    );
    googleUser = user;
    return user;
  }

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
