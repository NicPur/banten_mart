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
    final userModel = role == 'seller'
        ? UserModel.demoSeller().copyWithUid(uid)
        : UserModel.demoBuyer().copyWithUid(uid);
    user.value = userModel;
    return userModel;
  }

  Future<bool> login(String email, String password) async {
    isBusy.value = true;
    update();
    try {
      final uid = _authService.authenticate(email, password);
      if (uid == null) {
        Get.snackbar(
          'Gagal',
          'Email atau kata sandi tidak valid.',
          snackPosition: SnackPosition.BOTTOM,
          colorText: Colors.white,
        );
        return false;
      }
      final role = uid == AuthService.demoSellerUid ? 'seller' : 'buyer';
      _box.write(_kUid, uid);
      _box.write(_kRole, role);
      user.value = role == 'seller'
          ? UserModel.demoSeller().copyWithUid(uid)
          : UserModel.demoBuyer().copyWithUid(uid);
      return true;
    } finally {
      isBusy.value = false;
      update();
    }
  }

  Future<bool> register(String name, String email, String role) async {
    isBusy.value = true;
    update();
    try {
      final uid = _authService.register(name, email, role);
      if (uid == null) {
        Get.snackbar(
          'Gagal',
          'Data pendaftaran tidak valid.',
          snackPosition: SnackPosition.BOTTOM,
          colorText: Colors.white,
        );
        return false;
      }
      _box.write(_kUid, uid);
      _box.write(_kRole, role);
      user.value = role == 'seller'
          ? UserModel(id: uid, name: name, email: email, role: role)
          : UserModel(id: uid, name: name, email: email, role: role);
      return true;
    } finally {
      isBusy.value = false;
      update();
    }
  }

  void logout() {
    user.value = null;
    _box.remove(_kUid);
    _box.remove(_kRole);
  }
}

// Extension to allow overriding the uid on demo model instances.
extension _UserModelCopy on UserModel {
  UserModel copyWithUid(String newUid) =>
      UserModel(id: newUid, name: name, email: email, role: role);
}
