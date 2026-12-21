import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../controllers/auth_controller.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final user = await Get.find<AuthController>().restoreSession();
      if (!mounted) return;
      Get.offAllNamed(
        user == null
            ? AppRoutes.login
            : AppRoutes.afterAuth(seller: user.isSeller, checkout: false),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.store, size: 64, color: Color(0xFF125EAD)),
            SizedBox(height: 16),
            Text(
              'Pasar Banten',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF132C4A),
              ),
            ),
            SizedBox(height: 8),
            CircularProgressIndicator(color: Color(0xFF125EAD)),
            SizedBox(height: 16),
            Text('Memuat…', style: TextStyle(color: Color(0xFF486078))),
          ],
        ),
      ),
    );
  }
}
