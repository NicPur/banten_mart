import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthController extends GetxController {
  AuthController({AuthService? authService, GetStorage? storage})
      : _authService = authService ?? AuthService(),
        _storage = storage;

  final AuthService _authService;
  final GetStorage? _storage;

  GetStorage get _box => _storage ?? GetStorage();

  static const _kUid = 'session_uid';
  static const _kName = 'session_name';
  static const _kEmail = 'session_email';
  static const _kRole = 'session_role';

  var user = Rxn<UserModel>();
  var isBusy = RxBool(false);
  final authError = RxnString();

  var hasPassword = RxBool(false);

  bool get isAuthed => user.value != null;
  bool get isSeller => user.value?.isSeller ?? false;
  bool get isBuyer => user.value?.isBuyer ?? false;

  Future<UserModel?> restoreSession() async {
    final uid = _box.read<String>(_kUid);
    if (uid == null) return null;
    final firebaseUid = await _authService.currentFirebaseUid();
    if (firebaseUid == null || firebaseUid != uid) {
      await logout();
      return null;
    }
    final role = _box.read<String>(_kRole) ?? 'buyer';
    final name = _box.read<String>(_kName) ?? 'Pengguna';
    final email = _box.read<String>(_kEmail) ?? '';
    final userModel = UserModel(id: uid, name: name, email: email, role: role);
    user.value = userModel;
    hasPassword.value = _authService.hasPasswordProvider;
    return userModel;
  }

  Future<bool> login(
    String email,
    String password, {
    bool buyerOnly = false,
  }) async {
    if (isBusy.value) return false;
    isBusy.value = true;
    authError.value = null;
    try {
      final account = await _authService.loginWithEmail(
        email: email,
        password: password,
      );

      if (buyerOnly && !account.isBuyer) {
        await _authService.signOut();
        _showError('Gunakan akun pembeli untuk melakukan checkout.');
        return false;
      }

      await _saveSession(account);
      return true;
    } on FirebaseAuthException catch (e) {
      _showError(AuthService.mapAuthError(e));
      return false;
    } catch (_) {
      _showError('Gagal masuk ke Firebase Auth. Coba lagi.');
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<bool> loginWithGoogle({
    required Future<String?> Function() pickRoleForNewAccount,
    bool buyerOnly = false,
  }) async {
    if (isBusy.value) return false;
    isBusy.value = true;
    authError.value = null;
    try {
      final account = await _authService.signInWithGoogle(
        pickRoleForNewAccount: pickRoleForNewAccount,
      );

      if (buyerOnly && !account.isBuyer) {
        await _authService.signOut();
        _showError('Gunakan akun pembeli untuk melakukan checkout.');
        return false;
      }

      await _saveSession(account);
      return true;
    } on GoogleSignInException catch (e) {

      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      _showError('Login Google gagal. Coba lagi.');
      return false;
    } on FirebaseAuthException catch (e) {

      if (e.code == 'sign-in-cancelled') return false;
      _showError(AuthService.mapAuthError(e));
      return false;
    } catch (_) {
      _showError('Login Google gagal. Coba lagi.');
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    if (isBusy.value) return false;
    if (name.trim().isEmpty || email.trim().isEmpty || password.length < 6) {
      _showError('Lengkapi nama, email, dan kata sandi minimal 6 karakter.');
      return false;
    }
    if (role != 'buyer' && role != 'seller') {
      _showError('Peran akun tidak valid.');
      return false;
    }
    isBusy.value = true;
    authError.value = null;
    try {
      final account = await _authService.registerWithEmail(
        name: name,
        email: email,
        password: password,
        role: role,
      );
      await _saveSession(account);
      return true;
    } on FirebaseAuthException catch (e) {
      _showError(AuthService.mapAuthError(e));
      return false;
    } catch (_) {
      _showError('Pendaftaran gagal. Periksa koneksi lalu coba lagi.');
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<bool> createPassword(String newPassword) async {
    if (isBusy.value) return false;
    if (newPassword.length < 6) {
      _showError('Kata sandi minimal 6 karakter.');
      return false;
    }
    isBusy.value = true;
    authError.value = null;
    try {
      await _authService.createPassword(newPassword);
      hasPassword.value = true;
      return true;
    } on FirebaseAuthException catch (e) {
      _showError(AuthService.mapAuthError(e));
      return false;
    } catch (_) {
      _showError('Gagal membuat kata sandi. Coba lagi.');
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (isBusy.value) return false;
    if (currentPassword.isEmpty) {
      _showError('Kata sandi saat ini wajib diisi.');
      return false;
    }
    if (newPassword.length < 6) {
      _showError('Kata sandi baru minimal 6 karakter.');
      return false;
    }
    isBusy.value = true;
    authError.value = null;
    try {
      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _showError(AuthService.mapAuthError(e));
      return false;
    } catch (_) {
      _showError('Gagal mengganti kata sandi. Coba lagi.');
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<bool> updateName(String newName) async {
    final current = user.value;
    final trimmed = newName.trim();
    if (current == null || trimmed.isEmpty) {
      _showError('Nama tidak boleh kosong.');
      return false;
    }
    isBusy.value = true;
    authError.value = null;
    try {
      await _authService.updateDisplayName(uid: current.id, newName: trimmed);
      final updated = UserModel(
        id: current.id,
        name: trimmed,
        email: current.email,
        role: current.role,
      );
      await _saveSession(updated);
      return true;
    } on FirebaseAuthException catch (e) {
      _showError(AuthService.mapAuthError(e));
      return false;
    } catch (_) {
      _showError('Gagal memperbarui nama. Coba lagi.');
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  void _showError(String message) {
    authError.value = message;
    if (Get.testMode || Get.context == null) return;
    Get.snackbar(
      'Gagal',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFB00020),
      colorText: Colors.white,
    );
  }

  Future<void> _saveSession(UserModel account) async {
    await _box.write(_kRole, account.role);
    await _box.write(_kName, account.name);
    await _box.write(_kEmail, account.email);
    await _box.write(_kUid, account.id);
    user.value = account;
    hasPassword.value = _authService.hasPasswordProvider;
  }

  Future<void> logout() async {
    user.value = null;
    hasPassword.value = false;
    await _box.remove(_kUid);
    await _box.remove(_kName);
    await _box.remove(_kEmail);
    await _box.remove(_kRole);
    await _authService.signOut();
  }
}
