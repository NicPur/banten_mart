import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart';

class AuthService {
  AuthService({this.auth, this.firestore});

  static const usersCollection = 'users';

  final FirebaseAuth? auth;
  final FirebaseFirestore? firestore;

  FirebaseAuth get _auth => auth ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  Future<String?> currentFirebaseUid() async {
    try {
      final fbUser = await _auth.authStateChanges().first;
      return fbUser?.uid;
    } catch (_) {

      return null;
    }
  }

  Future<UserModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final credential = await _auth.signInWithEmailAndPassword(
      email: normalized,
      password: password,
    );
    final fbUser = credential.user;
    if (fbUser == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Akun tidak ditemukan.',
      );
    }

    final doc = await _db.collection(usersCollection).doc(fbUser.uid).get();
    final data = doc.data();
    if (data != null) {
      return UserModel(
        id: fbUser.uid,
        name: (data['name'] as String?)?.trim().isNotEmpty == true
            ? data['name'] as String
            : (fbUser.displayName ?? normalized.split('@').first),
        email: (data['email'] as String?) ?? fbUser.email ?? normalized,
        role: (data['role'] as String?) == 'seller' ? 'seller' : 'buyer',
      );
    }

    final fallback = UserModel(
      id: fbUser.uid,
      name: fbUser.displayName?.trim().isNotEmpty == true
          ? fbUser.displayName!
          : normalized.split('@').first,
      email: fbUser.email ?? normalized,
      role: 'buyer',
    );
    await _saveUserProfile(fallback);
    return fallback;
  }

  Future<UserModel> registerWithEmail({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final trimmedName = name.trim();
    final normalized = email.trim().toLowerCase();
    final normalizedRole = role == 'seller' ? 'seller' : 'buyer';

    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalized,
      password: password,
    );
    final fbUser = credential.user;
    if (fbUser == null) {
      throw FirebaseAuthException(
        code: 'unknown',
        message: 'Gagal membuat akun.',
      );
    }
    await fbUser.updateDisplayName(trimmedName);

    final userModel = UserModel(
      id: fbUser.uid,
      name: trimmedName,
      email: normalized,
      role: normalizedRole,
    );
    await _saveUserProfile(userModel);
    return userModel;
  }

  Future<UserModel> signInWithGoogle({
    required Future<String?> Function() pickRoleForNewAccount,
  }) async {
    const webClientId = String.fromEnvironment(
      'GOOGLE_WEB_CLIENT_ID',
      defaultValue:
          '813160821806-m87b7tqc6v2r9c06n7uj42gtq14mpo36.apps.googleusercontent.com',
    );
    if (webClientId.isEmpty) {
      throw FirebaseAuthException(
        code: 'operation-not-allowed',
        message: 'Login Google belum dikonfigurasi (GOOGLE_WEB_CLIENT_ID).',
      );
    }
    final signIn = GoogleSignIn.instance;
    await signIn.initialize(serverClientId: webClientId);
    final account = await signIn.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(
        code: 'invalid-credential',
        message: 'Token Google tidak tersedia.',
      );
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final result = await _auth.signInWithCredential(credential);
    final fbUser = result.user;
    if (fbUser == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Akun tidak ditemukan.',
      );
    }

    final doc = await _db.collection(usersCollection).doc(fbUser.uid).get();
    final data = doc.data();
    if (data != null) {
      return UserModel(
        id: fbUser.uid,
        name: (data['name'] as String?)?.trim().isNotEmpty == true
            ? data['name'] as String
            : (fbUser.displayName ?? (fbUser.email ?? '').split('@').first),
        email: (data['email'] as String?) ?? fbUser.email ?? account.email,
        role: (data['role'] as String?) == 'seller' ? 'seller' : 'buyer',
      );
    }

    final pickedRole = await pickRoleForNewAccount();
    if (pickedRole == null) {
      await signOut();
      throw FirebaseAuthException(
        code: 'sign-in-cancelled',
        message: 'Pendaftaran dibatalkan.',
      );
    }
    final fallback = UserModel(
      id: fbUser.uid,
      name: fbUser.displayName?.trim().isNotEmpty == true
          ? fbUser.displayName!
          : account.email.split('@').first,
      email: fbUser.email ?? account.email,
      role: pickedRole == 'seller' ? 'seller' : 'buyer',
    );
    await _saveUserProfile(fallback);
    return fallback;
  }

  bool get hasPasswordProvider {
    final fbUser = _auth.currentUser;
    if (fbUser == null) return false;
    return fbUser.providerData.any((info) => info.providerId == 'password');
  }

  Future<void> createPassword(String newPassword) async {
    final fbUser = _auth.currentUser;
    if (fbUser == null || fbUser.email == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Akun tidak ditemukan.',
      );
    }
    await fbUser.linkWithCredential(
      EmailAuthProvider.credential(email: fbUser.email!, password: newPassword),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final fbUser = _auth.currentUser;
    if (fbUser == null || fbUser.email == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Akun tidak ditemukan.',
      );
    }
    await fbUser.reauthenticateWithCredential(
      EmailAuthProvider.credential(
        email: fbUser.email!,
        password: currentPassword,
      ),
    );
    await fbUser.updatePassword(newPassword);
  }

  Future<void> updateDisplayName({
    required String uid,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    final fbUser = _auth.currentUser;
    if (fbUser != null) {
      await fbUser.updateDisplayName(trimmed);
    }
    await _db.collection(usersCollection).doc(uid).set({
      'name': trimmed,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _saveUserProfile(UserModel user) async {
    await _db.collection(usersCollection).doc(user.id).set({
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'role': user.role,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await GoogleSignIn.instance.signOut();
    } catch (_) {

    }
  }

  static String mapAuthError(FirebaseAuthException error) =>
      switch (error.code) {
        'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
        'weak-password' => 'Kata sandi minimal 6 karakter.',
        'invalid-email' => 'Format email tidak valid.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' => 'Email atau kata sandi salah.',
        'user-disabled' => 'Akun ini telah dinonaktifkan.',
        'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
        'network-request-failed' =>
          'Gagal terhubung ke server. Periksa koneksi internet.',
        'operation-not-allowed' =>
          'Login dengan metode ini belum diaktifkan di Firebase Console.',
        'sign-in-cancelled' => 'Pendaftaran dibatalkan.',
        'requires-recent-login' =>
          'Sesi sudah lama. Masuk ulang lalu coba lagi.',
        'provider-already-linked' => 'Akun ini sudah punya kata sandi.',
        'credential-already-in-use' =>
          'Email ini sudah dipakai akun lain. Masuk dengan email tersebut.',
        _ => error.message ?? 'Autentikasi gagal. Coba lagi.',
      };
}
