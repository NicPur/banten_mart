import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../models/product_model.dart';
import '../../controllers/catalog_controller.dart';
import '../../controllers/seller_controller.dart';
import '../widgets/motion.dart';
import 'seller_orders_page.dart';
import 'seller_products_page.dart';
import 'product_edit_page.dart';
import 'profile_page.dart';

/// Seller shell: bottom nav Beranda / Produk Saya / Tambah / Pesanan / Profil.
class SellerShellPage extends StatefulWidget {
  const SellerShellPage({super.key});

  @override
  State<SellerShellPage> createState() => _SellerShellPageState();
}

class _SellerShellPageState extends State<SellerShellPage> {
  static const _entrances = [
    PasarEntrance.seller,
    PasarEntrance.inventory,
    PasarEntrance.productForm,
    PasarEntrance.sellerOrders,
    PasarEntrance.profile,
  ];
  int _index = 0;

  @override
  void initState() {
    super.initState();
    final catalog = Get.find<CatalogController>();
    final seller = Get.find<SellerController>();
    catalog.init(requestLocation: false).whenComplete(seller.load);
  }

  void _goTo(int i) {
    if (i == _index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (i == 2 && Get.find<SellerController>().shop.value == null) {
      Get.toNamed(AppRoutes.shopEdit);
      return;
    }
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PasarTabEntrance(
        entrance: _entrances[_index],
        child: IndexedStack(
          index: _index,
          children: [
            _SellerHomeView(
              onEdit: () => _goTo(2),
              onManage: () => _goTo(1),
              onOrders: () => _goTo(3),
            ),
            const SellerProductsPage(),
            const ProductEditPage(),
            const SellerOrdersPage(),
            const ProfilePage(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        animationDuration: pasarDuration(
          context,
          const Duration(milliseconds: 180),
        ),
        elevation: 8,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        backgroundColor: Colors.white,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined, size: 22),
            selectedIcon: Icon(Icons.storefront, size: 22),
            label: 'Beranda', // ponytail: clean 11pt label via theme,
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_outlined, size: 22),
            selectedIcon: Icon(Icons.inventory, size: 22),
            label: 'Produk Saya', // ponytail: clean 11pt label via theme,
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline, size: 22),
            selectedIcon: Icon(Icons.add_circle, size: 22),
            label: 'Tambah', // ponytail: clean 11pt label via theme,
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined, size: 22),
            selectedIcon: Icon(Icons.receipt_long, size: 22),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outlined, size: 22),
            selectedIcon: Icon(Icons.person, size: 22),
            label: 'Profil', // ponytail: clean 11pt label via theme,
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
  final VoidCallback onOrders;

  const _SellerHomeView({
    required this.onEdit,
    required this.onManage,
    required this.onOrders,
  });

  @override
  Widget build(BuildContext context) {
    final seller = Get.find<SellerController>();
    return Obx(() {
      final shop = seller.shop.value;
      if (seller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (seller.error.value case final message?) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message),
              TextButton(
                onPressed: seller.load,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      }
      if (shop == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  size: 44,
                  color: Color(0xFF125EAD),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Buat toko pertamamu untuk mulai menjual.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => Get.toNamed(AppRoutes.shopEdit),
                  child: const Text('Buat toko'),
                ),
              ],
            ),
          ),
        );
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
                      '${shop.category} · ${shop.address}',
                      style: const TextStyle(
                        color: Color(0xFF486078),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: () => Get.toNamed(AppRoutes.shopEdit),
                          icon: const Icon(Icons.edit_location_alt_outlined),
                          label: const Text('Edit profil toko'),
                        ),
                        TextButton.icon(
                          onPressed: onOrders,
                          icon: const Icon(Icons.receipt_long_outlined),
                          label: Text('Pesanan (${seller.orders.length})'),
                        ),
                      ],
                    ),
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
                          Get.toNamed(AppRoutes.productEdit, arguments: p),
                    ),
                  ),
                ),
          ],
        ),
      );
    });
  }
}
