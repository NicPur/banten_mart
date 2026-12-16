import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../models/product_model.dart';
import '../../controllers/catalog_controller.dart';
import '../../controllers/seller_controller.dart';
import 'seller_products_page.dart';
import 'product_edit_page.dart';
import 'profile_page.dart';

/// Seller shell: bottom nav Beranda / Produk Saya / Tambah / Profil.
class SellerShellPage extends StatefulWidget {
  const SellerShellPage({super.key});

  @override
  State<SellerShellPage> createState() => _SellerShellPageState();
}

class _SellerShellPageState extends State<SellerShellPage> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    final catalog = Get.find<CatalogController>();
    final seller = Get.find<SellerController>();
    catalog.init();
    seller.load(ownerUid: 'demo-seller');
  }

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          _SellerHomeView(onEdit: () => _goTo(2), onManage: () => _goTo(1)),
          const SellerProductsPage(),
          const ProductEditPage(),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        elevation: 8,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        backgroundColor: Colors.white,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined, size: 22),
            selectedIcon: Icon(Icons.storefront, size: 22),
            label: 'Beranda',  // ponytail: clean 11pt label via theme,
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_outlined, size: 22),
            selectedIcon: Icon(Icons.inventory, size: 22),
            label: 'Produk Saya',  // ponytail: clean 11pt label via theme,
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline, size: 22),
            selectedIcon: Icon(Icons.add_circle, size: 22),
            label: 'Tambah',  // ponytail: clean 11pt label via theme,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outlined, size: 22),
            selectedIcon: Icon(Icons.person, size: 22),
            label: 'Profil',  // ponytail: clean 11pt label via theme,
          ),
        ],
      ),
    );
  }
}

/// Seller home: shop card + quick actions + active products list.
class _SellerHomeView extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onManage;

  const _SellerHomeView({required this.onEdit, required this.onManage});

  @override
  Widget build(BuildContext context) {
    final seller = Get.find<SellerController>();
    return Obx(() {
      final shop = seller.shop.value;
      if (shop == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      style: const TextStyle(
                        color: Color(0xFF132C4A),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${shop.category} — ${shop.address}',
                      style: const TextStyle(
                        color: Color(0xFF486078),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: onEdit,
                            child: const Text('Tambah Produk'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: onManage,
                            child: const Text('Kelola'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Produk Aktif',
              style: TextStyle(
                color: Color(0xFF132C4A),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            ...seller.products
                .where((p) => p.isActive)
                .map(
                  (p) => Card(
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
                          fontSize: 12,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit, color: Color(0xFF486078)),
                        tooltip: 'Edit produk',
                        onPressed: () =>
                            Get.toNamed(AppRoutes.productEdit, arguments: p),
                      ),
                      onTap: () =>
                          Get.toNamed(AppRoutes.productDetail, arguments: p),
                    ),
                  ),
                ),
          ],
        ),
      );
    });
  }
}
