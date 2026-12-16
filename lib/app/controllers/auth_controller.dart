import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Manages the demo session.
///
/// ponytail: local demo auth via [AuthService] + GetStorage for persistence.
/// Swappable for Firebase Auth (email/password + Google) in next phase.
class AuthController extends GetxController {
  final _box = GetStorage();
  final _authService = AuthService();

  static const _kUid = 'session_uid';
  static const _kRole = 'session_role';

  var user = Rxn<UserModel>();
  var isBusy = RxBool(false);

  bool get isAuthed => user.value != null;
  bool get isSeller => user.value?.isSeller ?? false;
  bool get isBuyer => user.value?.isBuyer ?? false;

  /// Restore session on app start. Returns the user or null.
  UserModel? restoreSession() {
    final uid = _box.read<String>(_kUid);
    if (uid == null) return null;
    final role = _box.read<String>(_kRole) ?? 'buyer';
    final userModel =
        _authService.findByUid(uid) ??
        UserModel(id: uid, name: 'Akun demo', email: '', role: role);
    user.value = userModel;
    return userModel;
  }

  Future<bool> login(
    String email,
    String password, {
    bool buyerOnly = false,
  }) async {
    if (isBusy.value) return false;
    isBusy.value = true;
    try {
      final account = _authService.authenticate(email, password);
      if (account == null || (buyerOnly && !account.isBuyer)) {
        Get.snackbar(
          'Gagal',
          buyerOnly
              ? 'Gunakan akun demo pembeli untuk checkout.'
              : 'Email atau kata sandi demo tidak valid.',
          snackPosition: SnackPosition.BOTTOM,
          colorText: Colors.white,
        );
        return false;
      }
      await _saveSession(account);
      return true;
    } finally {
      isBusy.value = false;
    }
  }

  Future<bool> register(String name, String email, String role) async {
    if (isBusy.value) return false;
    isBusy.value = true;
    try {
      final account = await _authService.register(name, email, role);
      if (account == null) {
        Get.snackbar(
          'Gagal',
          'Periksa data pendaftaran atau gunakan email yang belum terdaftar.',
          snackPosition: SnackPosition.BOTTOM,
          colorText: Colors.white,
        );
        return false;
      }
      await _saveSession(account);
      return true;
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> _saveSession(UserModel account) async {
    await _box.write(_kRole, account.role);
    await _box.write(_kUid, account.id);
    user.value = account;
  }

  void logout() {
    user.value = null;
    _box.remove(_kUid);
    _box.remove(_kRole);
  }
}
