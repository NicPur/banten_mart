import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../controllers/auth_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final auth = Get.put(AuthController());

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await auth.login(_emailCtrl.text.trim(), _passwordCtrl.text);
    if (ok && mounted) {
      _navigateToShell();
    }
  }

  void _navigateToShell() {
    final user = auth.user.value;
    if (user == null) return;
    final target = user.isSeller ? AppRoutes.sellerShell : AppRoutes.buyerShell;
    Get.offAllNamed(target);
  }

  Future<void> _quickLogin(String email) async {
    _emailCtrl.text = email;
    _passwordCtrl.text = 'demo';
    final ok = await auth.login(email, 'demo');
    if (ok && mounted) {
      _navigateToShell();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Masuk'),
        actions: [
          TextButton(
            onPressed: () => Get.toNamed(AppRoutes.register),
            child: const Text('Daftar'),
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
                  'Masuk ke Pasar Banten',
                  style: TextStyle(
                    color: Color(0xFF132C4A),
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 24),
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
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Kata sandi wajib' : null,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: auth.isBusy.value ? null : _login,
                  child: auth.isBusy.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Masuk'),
                ).animate().fadeIn(duration: 200.ms),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Akun demo cepat:',
                  style: const TextStyle(
                    color: Color(0xFF486078),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _quickLogin('budi@demo.id'),
                        icon: const Icon(Icons.person_outline, size: 18),
                        label: const Text('Pembeli Demo'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _quickLogin('siti@demo.id'),
                        icon: const Icon(Icons.storefront, size: 18),
                        label: const Text('Penjual Demo'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
