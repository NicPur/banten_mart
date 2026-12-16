import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/product_model.dart';

/// Product card: placeholder image, name, price, stock, shop.
class ProductCard extends StatelessWidget {
  final ProductModel product;
  final String? shopName;
  final String? distanceLabel;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.shopName,
    this.distanceLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: product.imagePath != null
                    ? Image.file(
                        File(product.imagePath!),
                        fit: BoxFit.cover,
                        width: 64,
                        height: 64,
                      )
                    : Container(
                        color: const Color(0xFFDCE7F1),
                        child: const Icon(
                          Icons.image,
                          color: Color(0xFF486078),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        color: Color(0xFF132C4A),
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (shopName != null)
                      Text(
                        shopName!,
                        style: const TextStyle(
                          color: Color(0xFF486078),
                          fontSize: 13,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          ProductModel.formatRupiah(product.price),
                          style: const TextStyle(
                            color: Color(0xFF125EAD),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Stok ${product.stock}',
                          style: const TextStyle(
                            color: Color(0xFF486078),
                            fontSize: 12,
                          ),
                        ),
                        if (distanceLabel != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            distanceLabel!,
                            style: const TextStyle(
                              color: Color(0xFF486078),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
