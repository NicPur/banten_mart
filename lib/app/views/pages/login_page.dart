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

  Future<void> _quickLogin(String email) async {
    _emailCtrl.text = email;
    _passwordCtrl.text = 'demo';
    final ok = await auth.login(email, 'demo', buyerOnly: _checkout);
    if (ok && mounted) {
      _navigateToShell();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Obx(
            () => ConstrainedBox(
              // ponytail: card max width for tablet; remove ConstrainedBox if
              // we want it to stretch on wide screens.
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
                        // Header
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
                        const SizedBox(height: 4),
                        const Center(
                          child: Text(
                            'Akun demo Pasar Banten',
                            style: TextStyle(
                              color: Color(0xFF486078),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Quick demo login buttons (primary CTA)
                        Row(
                          children: [
                            Expanded(
                              child:
                                  _PillButton(
                                        label: 'Pembeli Demo',
                                        icon: Icons.person_outline,
                                        isPrimary: true,
                                        onPressed: auth.isBusy.value
                                            ? null
                                            : () => _quickLogin('budi@demo.id'),
                                      )
                                      .pasarAnimate(context)
                                      .fadeIn(delay: 150.ms, duration: 300.ms),
                            ),
                            if (!_checkout) const SizedBox(width: 12),
                            if (!_checkout)
                              Expanded(
                                child:
                                    _PillButton(
                                          label: 'Penjual Demo',
                                          icon: Icons.storefront,
                                          isPrimary: true,
                                          onPressed: auth.isBusy.value
                                              ? null
                                              : () =>
                                                    _quickLogin('siti@demo.id'),
                                        )
                                        .pasarAnimate(context)
                                        .fadeIn(
                                          delay: 250.ms,
                                          duration: 300.ms,
                                        ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Divider with text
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
                        // Email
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
                        // Password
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
                        // Login button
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
                        const SizedBox(height: 16),
                        // Footer link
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

class _PillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback? onPressed;

  const _PillButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: const Color(0xFF125EAD),
          borderRadius: BorderRadius.circular(28),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            height: 48,
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
