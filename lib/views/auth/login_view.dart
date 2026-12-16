import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_pages.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login BantenMart')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Get.offNamed(AppRoutes.home),
          child: const Text('Masuk ke Katalog (Sementara)'),
        ),
      ),
    );
  }
}