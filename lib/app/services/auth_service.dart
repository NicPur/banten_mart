import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

/// Layanan autentikasi menggunakan Firebase Authentication (Email/Password)
/// dan Cloud Firestore (`users/{uid}`) untuk menyimpan peran (`buyer`/`seller`),
/// dengan dukungan akun demo lokal (`budi@demo.id` / `siti@demo.id`).
class AuthService {
  AuthService({this.auth, this.firestore});

  static const usersCollection = 'users';

  final FirebaseAuth? auth;
  final FirebaseFirestore? firestore;

  FirebaseAuth get _auth => auth ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  /// Cek apakah [email] adalah salah satu akun demo bawaan.
  bool isDemoEmail(String email) {
    final normalized = email.trim().toLowerCase();
    return normalized == UserModel.demoBuyer().email ||
        normalized == UserModel.demoSeller().email;
  }

  /// Autentikasi cepat untuk akun demo bawaan (`budi@demo.id` / `siti@demo.id`).
  UserModel? authenticateDemo(String email, String password) {
    if (password.isEmpty) return null;
    final normalized = email.trim().toLowerCase();
    if (normalized == UserModel.demoBuyer().email) return UserModel.demoBuyer();
    if (normalized == UserModel.demoSeller().email) {
      return UserModel.demoSeller();
    }
    return null;
  }

  UserModel? findDemoByUid(String id) {
    if (id == UserModel.demoBuyer().id) return UserModel.demoBuyer();
    if (id == UserModel.demoSeller().id) return UserModel.demoSeller();
    return null;
  }

  /// Masuk menggunakan email dan kata sandi via Firebase Auth.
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

    // Fallback jika user sudah ada di Firebase Auth namun dokumen Firestore belum dibuat.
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

  /// Mendaftarkan akun baru ke Firebase Auth lalu menyimpan peran ke Firestore `users`.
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

  /// Memperbarui nama pengguna di Firebase Auth dan Firestore (`users/{uid}`).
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

  /// Keluar dari sesi Firebase Auth.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // Abaikan jika FirebaseAuth belum diinisialisasi (mis. pada test unit).
    }
  }

  /// Menerjemahkan kode error FirebaseAuth ke pesan bahasa Indonesia.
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
          'Login Email/Password belum diaktifkan di Firebase Console.',
        _ => error.message ?? 'Autentikasi gagal. Coba lagi.',
      };
}