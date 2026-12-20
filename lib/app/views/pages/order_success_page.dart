import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../controllers/order_controller.dart';

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final argument = Get.arguments;
    final order = Get.isRegistered<OrderController>()
        ? Get.find<OrderController>()
        : null;
    final count = argument is int
        ? argument
        : order != null && order.lastOrderIds.isNotEmpty
        ? order.lastOrderIds.length
        : 1;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          color: const Color(0xFFC1E2FF),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF125EAD)
                                  .withValues(alpha: 0.15),
                              blurRadius: 24,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_circle,
                          size: 64,
                          color: Color(0xFF125EAD),
                        ),
                      )
                      .animate(autoPlay: !reduced, value: reduced ? 1 : null)
                      .fadeIn(duration: 280.ms)
                      .scale(
                        begin: const Offset(0.9, 0.9),
                        end: const Offset(1.0, 1.0),
                        curve: Curves.easeOut,
                        duration: 320.ms,
                      ),
                  const SizedBox(height: 20),
                  const Text(
                    'Pembayaran simulasi berhasil',
                    style: TextStyle(
                      color: Color(0xFF132C4A),
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$count pesanan dicatat dan diteruskan ke penjual.',
                    style: const TextStyle(color: Color(0xFF486078)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 36),
                  // Modern pill-style buttons
                  Column(
                    children: [
                      _PillButton(
                            label: 'Lihat Riwayat',
                            icon: Icons.history,
                            isPrimary: true,
                            onPressed: () => Get.offNamed(AppRoutes.history),
                          )
                          .animate(
                            autoPlay: !reduced,
                            value: reduced ? 1 : null,
                          )
                          .fadeIn(duration: 170.ms),
                      const SizedBox(height: 12),
                      _PillButton(
                            label: 'Ke Katalog',
                            icon: Icons.home_outlined,
                            isPrimary: false,
                            onPressed: () =>
                                Get.offAllNamed(AppRoutes.buyerShell),
                          )
                          .animate(
                            autoPlay: !reduced,
                            value: reduced ? 1 : null,
                          )
                          .fadeIn(duration: 170.ms),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Modern pill-style button with icon, ripple, and scale-on-press animation.
class _PillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onPressed;

  const _PillButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isPrimary ? const Color(0xFF125EAD) : Colors.white;
    final fg = isPrimary ? Colors.white : const Color(0xFF125EAD);
    final border = isPrimary
        ? Border.all(color: Colors.transparent)
        : Border.all(color: const Color(0xFFDCE7F1));

    return SizedBox(
      width: double.maxFinite,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(28),
            border: border,
            boxShadow: isPrimary
                ? [
                    BoxShadow(
                      color: const Color(0xFF125EAD).withValues(alpha: 0.3),
                      blurRadius: 12,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(28),
            child: Container(
              height: 52,
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: fg, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
