import '../widgets/motion.dart';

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
  final auth = Get.find<AuthController>();
  final _checkout = Get.arguments == AppRoutes.checkout;
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await auth.login(
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
      buyerOnly: _checkout,
    );
    if (ok && mounted) {
      _navigateToShell();
    }
  }

  void _navigateToShell() {
    final user = auth.user.value;
    if (user == null) return;
    final target = AppRoutes.afterAuth(
      seller: user.isSeller,
      checkout: _checkout,
    );
    if (_checkout) {
      Get.offNamed(target);
    } else {
      Get.offAllNamed(target);
    }
  }

  Future<void> _loginWithGoogle() async {
    final ok = await auth.loginWithGoogle(
      pickRoleForNewAccount: _pickRoleForNewAccount,
      buyerOnly: _checkout,
    );
    if (ok && mounted) _navigateToShell();
  }

  Future<String?> _pickRoleForNewAccount() async {
    if (!mounted) return null;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Akun baru'),
        content: const Text(
          'Akun Google ini belum terdaftar. Daftar sebagai:',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'buyer'),
            child: const Text('Pembeli'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'seller'),
            child: const Text('Penjual'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Obx(
            () => ConstrainedBox(

              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE0E7EF)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [

                        Center(
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: const Color(0xFFC1E2FF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.storefront,
                              size: 28,
                              color: Color(0xFF125EAD),
                            ),
                          ),
                        ).pasarAnimate(context).fadeIn(duration: 250.ms),
                        const SizedBox(height: 12),
                        Center(
                          child: Text(
                            _checkout
                                ? 'Masuk untuk checkout'
                                : 'Masuk ke Pasar Banten',
                            style: const TextStyle(
                              color: Color(0xFF132C4A),
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 20),

                        Row(
                          children: [
                            const Expanded(
                              child: Divider(color: Color(0xFFE0E7EF)),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'atau dengan email',
                                style: TextStyle(
                                  color: Color(0xFF486078)
                                      .withValues(alpha: 0.8),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const Expanded(
                              child: Divider(color: Color(0xFFE0E7EF)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            prefixIcon: const Icon(
                              Icons.email_outlined,
                              color: Color(0xFF486078),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFDCE7F1),
                              ),
                            ),
                          ),
                          validator: (v) =>
                              (v == null || v.isEmpty || !v.contains('@'))
                              ? 'Email tidak valid'
                              : null,
                        ),
                        const SizedBox(height: 14),

                        TextFormField(
                          controller: _passwordCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Kata Sandi',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: Color(0xFF486078),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Color(0xFF486078),
                                size: 20,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFDCE7F1),
                              ),
                            ),
                          ),
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Kata sandi wajib'
                              : null,
                        ),
                        const SizedBox(height: 20),

                        FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF125EAD),
                                minimumSize: const Size.fromHeight(52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: auth.isBusy.value ? null : _login,
                              child: auth.isBusy.value
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Masuk',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            )
                            .pasarAnimate(context)
                            .fadeIn(delay: 300.ms, duration: 300.ms),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: auth.isBusy.value
                              ? null
                              : _loginWithGoogle,
                          icon: const Icon(Icons.login, size: 18),
                          label: const Text('Masuk dengan Google'),
                        ),
                        const SizedBox(height: 16),

                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Belum punya akun? ',
                                style: TextStyle(
                                  color: Color(0xFF486078),
                                  fontSize: 13,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Get.toNamed(
                                  AppRoutes.register,
                                  arguments: _checkout
                                      ? AppRoutes.checkout
                                      : null,
                                ),
                                child: const Text(
                                  'Daftar',
                                  style: TextStyle(
                                    color: Color(0xFF125EAD),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
