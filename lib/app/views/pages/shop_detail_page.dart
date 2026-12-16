import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../models/shop_model.dart';
import '../../models/product_model.dart';
import '../../controllers/catalog_controller.dart';
import '../../services/location_service.dart';

class ShopDetailPage extends StatefulWidget {
  final ShopModel shop;

  const ShopDetailPage({super.key, required this.shop});

  @override
  State<ShopDetailPage> createState() => _ShopDetailPageState();
}

class _ShopDetailPageState extends State<ShopDetailPage> {
  final catalog = Get.put(CatalogController());
  String? _distanceLabel;

  @override
  void initState() {
    super.initState();
    _loadDistance();
  }

  Future<void> _loadDistance() async {
    final svc = LocationService();
    final pos = await svc.getCurrentPosition();
    if (pos == null) {
      setState(() => _distanceLabel = 'Izin lokasi ditolak');
      return;
    }
    final km = LocationService.haversineKm(
      pos.latitude,
      pos.longitude,
      widget.shop.lat,
      widget.shop.lng,
    );
    setState(() => _distanceLabel = LocationService.formatDistance(km));
  }

  @override
  Widget build(BuildContext context) {
    final shop = widget.shop;
    return Scaffold(
      appBar: AppBar(title: Text(shop.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.location_on, color: Color(0xFF125EAD)),
            title: Text(
              shop.address,
              style: const TextStyle(color: Color(0xFF132C4A), fontSize: 14),
            ),
            subtitle: _distanceLabel != null
                ? Text(
                    _distanceLabel!,
                    style: const TextStyle(
                      color: Color(0xFF125EAD),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 8),
          if (shop.description.isNotEmpty) ...[
            const Text(
              'Tentang toko',
              style: TextStyle(
                color: Color(0xFF132C4A),
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              shop.description,
              style: const TextStyle(color: Color(0xFF486078)),
            ),
            const SizedBox(height: 16),
          ],
          const Text(
            'Produk di toko ini',
            style: TextStyle(
              color: Color(0xFF132C4A),
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Obx(() {
            final shopProducts = catalog.products
                .where((p) => p.shopId == shop.id)
                .toList();
            if (shopProducts.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'Belum ada produk di toko ini.',
                    style: TextStyle(color: Color(0xFF486078)),
                  ),
                ),
              );
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: shopProducts.length,
              itemBuilder: (_, i) {
                final p = shopProducts[i];
                return Card(
                  child: ListTile(
                    title: Text(
                      p.name,
                      style: const TextStyle(
                        color: Color(0xFF132C4A),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${ProductModel.formatRupiah(p.price)} • Stok ${p.stock} • ${p.category}',
                      style: const TextStyle(
                        color: Color(0xFF486078),
                        fontSize: 13,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Color(0xFF486078),
                    ),
                    onTap: () =>
                        Get.toNamed(AppRoutes.productDetail, arguments: p),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }
}
