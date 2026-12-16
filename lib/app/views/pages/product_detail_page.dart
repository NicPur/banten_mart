import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../models/product_model.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/catalog_controller.dart';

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

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: SizedBox(
                        width: 200,
                        height: 200,
                        child: product.imagePath != null
                            ? Image.file(
                                File(product.imagePath!),
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: const Color(0xFFDCE7F1),
                                child: const Icon(
                                  Icons.image,
                                  size: 64,
                                  color: Color(0xFF486078),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      product.name,
                      style: const TextStyle(
                        color: Color(0xFF132C4A),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (shop != null) ...[
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          shop.name,
                          style: const TextStyle(
                            color: Color(0xFF132C4A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${shop.category} — ${shop.address}',
                          style: const TextStyle(
                            color: Color(0xFF486078),
                            fontSize: 13,
                          ),
                        ),
                        onTap: () =>
                            Get.toNamed(AppRoutes.shopDetail, arguments: shop),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (product.description.isNotEmpty) ...[
                      Text(
                        'Deskripsi',
                        style: const TextStyle(
                          color: Color(0xFF132C4A),
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.description,
                        style: const TextStyle(color: Color(0xFF486078)),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          ProductModel.formatRupiah(product.price),
                          style: const TextStyle(
                            color: Color(0xFF125EAD),
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                        Text(
                          'Stok: ${product.stock}',
                          style: const TextStyle(
                            color: Color(0xFF486078),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _qty < product.stock
                          ? () => setState(() => _qty++)
                          : null,
                      child: const Text('+'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                      child: const Text('−'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 60,
                    child: Center(
                      child: Text(
                        '$_qty',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF132C4A),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF125EAD),
                      ),
                      onPressed: () async {
                        for (int i = 0; i < _qty; i++) {
                          await cart.add(product);
                        }
                        if (mounted) {
                          Get.back();
                        }
                      },
                      child: const Text('Keranjang'),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 200.ms),
          ],
        ),
      ),
    );
  }
}
