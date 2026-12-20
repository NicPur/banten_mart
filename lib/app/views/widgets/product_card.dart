import 'motion.dart';

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/product_model.dart';

/// Product card: rounded thumbnail, name, price, stock chip, optional shop
/// and distance. Presses scale slightly for tactile feedback.
class ProductCard extends StatefulWidget {
  final ProductModel product;
  final String? shopName;
  final String? distanceLabel;
  final VoidCallback? onTap;
  final int index;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.shopName,
    this.distanceLabel,
    this.index = 0,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _pressed = false;

  Widget _buildProductImage(String? path) {
    final fallback = Container(
      color: const Color(0xFFDCE7F1),
      child: const Icon(
        Icons.image_outlined,
        color: Color(0xFF486078),
      ),
    );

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
    final p = widget.product;
    final outOfStock = p.stock <= 0;

    return AnimatedScale(
          scale: _pressed ? 0.975 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: widget.onTap,
              onTapDown: (_) => setState(() => _pressed = true),
              onTapCancel: () => setState(() => _pressed = false),
              onTapUp: (_) => setState(() => _pressed = false),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFDCE7F1)),
                ),
                child: Row(
                  children: [
                    // Thumbnail
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 68,
                        height: 68,
                        child: _buildProductImage(p.imagePath),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: const TextStyle(
                              color: Color(0xFF132C4A),
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.shopName != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              widget.shopName!,
                              style: const TextStyle(
                                color: Color(0xFF486078),
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                ProductModel.formatRupiah(p.price),
                                style: const TextStyle(
                                  color: Color(0xFF125EAD),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              _StockChip(stock: p.stock, danger: outOfStock),
                              if (widget.distanceLabel != null)
                                Text(
                                  widget.distanceLabel!,
                                  style: const TextStyle(
                                    color: Color(0xFF486078),
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: Color(0xFFB9C7D6),
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
        .pasarAnimate(context)
        .fadeIn(
          delay: Duration(milliseconds: 40 * widget.index.clamp(0, 8)),
          duration: 260.ms,
        )
        .slideY(
          begin: 0.15,
          end: 0,
          delay: Duration(milliseconds: 40 * widget.index.clamp(0, 8)),
          duration: 300.ms,
          curve: Curves.easeOut,
        );
  }
}

class _StockChip extends StatelessWidget {
  final int stock;
  final bool danger;

  const _StockChip({required this.stock, required this.danger});

  @override
  Widget build(BuildContext context) {
    final fg = danger ? const Color(0xFFB00020) : const Color(0xFF125EAD);
    final bg = danger ? const Color(0xFFFFE0E0) : const Color(0xFFC1E2FF);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        danger ? 'Habis' : 'Stok $stock',
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}