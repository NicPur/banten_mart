import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    // ponytail: demo session is not persisted in GetStorage yet; always
    // route to login. Real Firebase auth session restore goes here next phase.
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Get.offAndToNamed(AppRoutes.login);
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
