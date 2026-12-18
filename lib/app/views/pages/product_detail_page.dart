import '../widgets/motion.dart';

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../models/product_model.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/catalog_controller.dart';

/// Product detail: immersive image header, price/stock, shop card,
/// description, sticky quantity stepper + add-to-cart bar.
class ProductDetailPage extends StatefulWidget {
  final ProductModel product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final cart = Get.put(CartController());
  final catalog = Get.put(CatalogController());

  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final shop = catalog.shops.where((s) => s.id == product.shopId).firstOrNull;
    final outOfStock = product.stock <= 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FC),
      body: CustomScrollView(
        slivers: [
          // Immersive image header
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            stretch: true,
            backgroundColor: const Color(0xFFF5F9FC),
            foregroundColor: const Color(0xFF132C4A),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: _ImageHeader(product: product),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Name + category chip
                  Text(
                        product.name,
                        style: const TextStyle(
                          color: Color(0xFF132C4A),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          height: 1.25,
                        ),
                      )
                      .pasarAnimate(context)
                      .fadeIn(duration: 260.ms)
                      .slideY(
                        begin: 0.12,
                        end: 0,
                        duration: 300.ms,
                        curve: Curves.easeOut,
                      ),
                  const SizedBox(height: 10),
                  Row(
                        children: [
                          _Chip(
                            label: product.category.isEmpty
                                ? 'umum'
                                : product.category,
                            icon: Icons.sell_outlined,
                          ),
                          const SizedBox(width: 8),
                          _Chip(
                            label: outOfStock
                                ? 'Stok habis'
                                : 'Stok ${product.stock}',
                            icon: Icons.inventory_2_outlined,
                            danger: outOfStock,
                          ),
                        ],
                      )
                      .pasarAnimate(context)
                      .fadeIn(delay: 80.ms, duration: 260.ms),
                  const SizedBox(height: 16),
                  // Price card
                  Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFDCE7F1)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.payments_outlined,
                              size: 20,
                              color: Color(0xFF125EAD),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Harga',
                              style: TextStyle(
                                color: Color(0xFF486078),
                                fontSize: 13,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              ProductModel.formatRupiah(product.price),
                              style: const TextStyle(
                                color: Color(0xFF125EAD),
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                              ),
                            ),
                          ],
                        ),
                      )
                      .pasarAnimate(context)
                      .fadeIn(delay: 140.ms, duration: 280.ms),
                  const SizedBox(height: 12),
                  // Shop card
                  if (shop != null)
                    Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => Get.toNamed(
                              AppRoutes.shopDetail,
                              arguments: shop,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFDCE7F1),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFC1E2FF),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        shop.name.isEmpty
                                            ? '?'
                                            : shop.name[0].toUpperCase(),
                                        style: const TextStyle(
                                          color: Color(0xFF125EAD),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          shop.name,
                                          style: const TextStyle(
                                            color: Color(0xFF132C4A),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          shop.address,
                                          style: const TextStyle(
                                            color: Color(0xFF486078),
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: Color(0xFF486078),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .pasarAnimate(context)
                        .fadeIn(delay: 200.ms, duration: 280.ms),
                  if (product.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFDCE7F1)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.notes,
                                    size: 18,
                                    color: Color(0xFF125EAD),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Deskripsi',
                                    style: TextStyle(
                                      color: Color(0xFF132C4A),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                product.description,
                                style: const TextStyle(
                                  color: Color(0xFF486078),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        )
                        .pasarAnimate(context)
                        .fadeIn(delay: 260.ms, duration: 280.ms),
                  ],
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Obx(
        () => _AddToCartBar(
          qty: _qty,
          price: product.price,
          stock: product.stock,
          busy: cart.isBusy.value,
          onDec: _qty > 1 ? () => setState(() => _qty--) : null,
          onInc: _qty < product.stock ? () => setState(() => _qty++) : null,
          onAdd: outOfStock
              ? null
              : () async {
                  final added = await cart.add(product, qty: _qty);
                  if (added && context.mounted) Navigator.of(context).pop();
                },
        ),
      ),
    );
  }
}

/// Image header with gradient scrim and slow zoom-in entrance.
class _ImageHeader extends StatelessWidget {
  final ProductModel product;

  const _ImageHeader({required this.product});

  Widget _buildImage() {
    final fallback = Container(
      color: const Color(0xFFDCE7F1),
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          size: 64,
          color: Color(0xFF486078),
        ),
      ),
    );

    final path = product.imagePath;
    if (path == null || path.isEmpty) return fallback;

    if (path.startsWith('data:image')) {
      try {
        final base64Str = path.split(',').last;
        return Image.memory(
          base64Decode(base64Str),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        );
      } catch (_) {
        return fallback;
      }
    }

    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = _buildImage();

    return Stack(
      fit: StackFit.expand,
      children: [
        image
            .pasarAnimate(context)
            .fadeIn(duration: 320.ms)
            .scale(
              begin: const Offset(1.08, 1.08),
              end: const Offset(1, 1),
              duration: 600.ms,
              curve: Curves.easeOut,
            ),
        // Scrim so the app bar icons stay readable.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.center,
              colors: [Color(0x33000000), Colors.transparent],
            ),
          ),
        ),
      ],
    );
  }
}

/// Small pill chip for category / stock.
class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool danger;

  const _Chip({required this.label, required this.icon, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final fg = danger ? const Color(0xFFB00020) : const Color(0xFF125EAD);
    final bg = danger ? const Color(0xFFFFE0E0) : const Color(0xFFC1E2FF);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Sticky bottom bar: quantity stepper + add-to-cart with live total.
class _AddToCartBar extends StatelessWidget {
  final int qty;
  final int price;
  final int stock;
  final bool busy;
  final VoidCallback? onDec;
  final VoidCallback? onInc;
  final VoidCallback? onAdd;

  const _AddToCartBar({
    required this.qty,
    required this.price,
    required this.stock,
    required this.busy,
    required this.onDec,
    required this.onInc,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onAdd != null;
    return Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                // Quantity stepper: − left, qty, + right
                Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F9FC),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: const Color(0xFFDCE7F1)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: onDec,
                        icon: const Icon(Icons.remove, size: 20),
                        color: const Color(0xFF132C4A),
                        tooltip: 'Kurangi',
                      ),
                      SizedBox(
                        width: 24,
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: pasarDuration(
                              context,
                              const Duration(milliseconds: 160),
                            ),
                            transitionBuilder: (child, anim) => ScaleTransition(
                              scale: anim,
                              child: FadeTransition(
                                opacity: anim,
                                child: child,
                              ),
                            ),
                            child: Text(
                              '$qty',
                              key: ValueKey(qty),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF132C4A),
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: onInc,
                        icon: const Icon(Icons.add, size: 20),
                        color: const Color(0xFF125EAD),
                        tooltip: 'Tambah',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Add to cart
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF125EAD),
                        disabledBackgroundColor: const Color(0xFFB9C7D6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      onPressed: busy ? null : onAdd,
                      child: busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.add_shopping_cart, size: 18),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    enabled
                                        ? 'Tambah • ${ProductModel.formatRupiah(price * qty)}'
                                        : 'Stok habis',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
        .pasarAnimate(context)
        .slideY(begin: 0.4, end: 0, duration: 350.ms, curve: Curves.easeOut);
  }
}