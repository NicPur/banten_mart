import '../widgets/motion.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../controllers/auth_controller.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _role = 'buyer';
  final auth = Get.find<AuthController>();
  final _checkout = Get.arguments == AppRoutes.checkout;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _afterSuccess() async {
    final user = auth.user.value;
    if (user == null) return;
    final target = AppRoutes.afterAuth(
      seller: user.isSeller,
      checkout: _checkout,
    );
    if (_checkout) {
      Get.offNamedUntil(
        target,
        (route) =>
            route.settings.name != AppRoutes.login &&
            route.settings.name != AppRoutes.register,
      );
    } else {
      Get.offAllNamed(target);
    }
  }

  Future<void> _register() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await auth.register(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      role: _role,
    );
    if (ok && mounted) await _afterSuccess();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar'),
        actions: [
          TextButton(
            onPressed: () => Get.offAndToNamed(
              AppRoutes.login,
              arguments: _checkout ? AppRoutes.checkout : null,
            ),
            child: const Text('Masuk'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Obx(
          () => Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Buat akun baru',
                  style: TextStyle(
                    color: Color(0xFF132C4A),
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.isEmpty || !v.contains('@'))
                      ? 'Email tidak valid'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Kata Sandi',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Kata sandi wajib';
                    if (v.length < 6) return 'Kata sandi minimal 6 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Pilih peran',
                  style: TextStyle(
                    color: Color(0xFF132C4A),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _roleSelector('Pembeli', 'buyer')),
                    if (!_checkout) const SizedBox(width: 12),
                    if (!_checkout)
                      Expanded(child: _roleSelector('Penjual', 'seller')),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: auth.isBusy.value ? null : _register,
                  child: auth.isBusy.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Daftar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleSelector(String label, String value) {
    final selected = _role == value;
    return GestureDetector(
      onTap: () => setState(() => _role = value),
      child: AnimatedContainer(
        duration: pasarDuration(context, const Duration(milliseconds: 150)),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFC1E2FF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF125EAD) : const Color(0xFFDCE7F1),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              value == 'buyer' ? Icons.shopping_bag : Icons.storefront,
              color: selected
                  ? const Color(0xFF125EAD)
                  : const Color(0xFF486078),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? const Color(0xFF125EAD)
                    : const Color(0xFF486078),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
