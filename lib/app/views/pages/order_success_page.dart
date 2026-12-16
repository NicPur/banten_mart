import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../controllers/order_controller.dart';

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key});
  Widget build(BuildContext context) {
    // ponytail: order count read from controller if present, else fallback 1.
    final order = Get.isRegistered<OrderController>()
        ? Get.find<OrderController>()
        : null;
    final count = order != null && order.lastOrderIds.isNotEmpty
        ? order.lastOrderIds.length
        : 1;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC1E2FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 56,
                    color: Color(0xFF125EAD),
                  ),
                ).animate().fadeIn(duration: 300.ms),
                const SizedBox(height: 24),
                const Text(
                  'Pembayaran simulasi berhasil',
                  style: TextStyle(
                    color: Color(0xFF132C4A),
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '$count pesanan dicatat dengan status selesai.',
                  style: const TextStyle(color: Color(0xFF486078)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => Get.offNamed(AppRoutes.history),
                      icon: const Icon(Icons.history),
                      label: const Text('Lihat Riwayat'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => Get.offNamed(AppRoutes.buyerShell),
                      child: const Text('Ke Katalog'),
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
