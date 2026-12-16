import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../controllers/auth_controller.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Obx(() {
        final user = auth.user.value;
        if (user == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Belum masuk.',
                  style: TextStyle(color: Color(0xFF486078)),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => Get.offAllNamed(AppRoutes.login),
                  icon: const Icon(Icons.login),
                  label: const Text('Masuk'),
                ),
              ],
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFC1E2FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person,
                  size: 40,
                  color: const Color(0xFF125EAD),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                user.name,
                style: const TextStyle(
                  color: Color(0xFF132C4A),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                user.email,
                style: const TextStyle(color: Color(0xFF486078)),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: user.isSeller
                      ? const Color(0xFFFDE68A)
                      : const Color(0xFFC1E2FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  user.isSeller ? 'Akun Penjual' : 'Akun Pembeli',
                  style: const TextStyle(
                    color: Color(0xFF132C4A),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () {
                auth.logout();
                Get.offAllNamed(AppRoutes.login);
              },
              icon: const Icon(Icons.logout),
              label: const Text('Keluar'),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Data demo — sesi tersimpan lokal.',
                style: TextStyle(color: Color(0xFF486078), fontSize: 12),
              ),
            ),
          ],
        );
      }),
    );
  }
}
