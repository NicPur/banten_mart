import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../controllers/catalog_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/order_controller.dart';

import '../widgets/product_card.dart';
import '../widgets/motion.dart';
import 'search_page.dart';
import 'cart_page.dart';
import 'history_page.dart';
import 'profile_page.dart';

/// Buyer shell: bottom nav Beranda / Cari / Keranjang / Riwayat / Profil.
class BuyerShellPage extends StatefulWidget {
  const BuyerShellPage({super.key});

  @override
  State<BuyerShellPage> createState() => _BuyerShellPageState();
}

class _BuyerShellPageState extends State<BuyerShellPage> {
  static const _entrances = [
    PasarEntrance.catalog,
    PasarEntrance.search,
    PasarEntrance.cart,
    PasarEntrance.history,
    PasarEntrance.profile,
  ];
  int _index = 0;

  late final CatalogController _catalog;
  late final CartController _cart;

  @override
  void initState() {
    super.initState();
    _catalog = Get.find<CatalogController>();
    _cart = Get.find<CartController>();
    Get.find<OrderController>();
    _catalog.init();
    _cart.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PasarTabEntrance(
        entrance: _entrances[_index],
        child: IndexedStack(
          index: _index,
          children: const [
            _BuyerHomeView(),
            SearchPage(),
            CartPage(),
            HistoryPage(),
            ProfilePage(),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFDCE7F1))),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            iconTheme: WidgetStateProperty.resolveWith(
              (states) => IconThemeData(
                color: states.contains(WidgetState.selected)
                    ? const Color(0xFF125EAD)
                    : const Color(0xFF486078),
              ),
            ),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final active = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active
                    ? const Color(0xFF125EAD)
                    : const Color(0xFF486078),
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) {
              if (i == _index) return;
              FocusManager.instance.primaryFocus?.unfocus();
              setState(() => _index = i);
            },
            animationDuration: pasarDuration(
              context,
              const Duration(milliseconds: 180),
            ),
            elevation: 0,
            indicatorColor: const Color(0xFFDCEEFF),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            backgroundColor: Colors.white,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, size: 22),
                selectedIcon: Icon(Icons.home, size: 22),
                label: 'Beranda', // ponytail: clean 11pt label via theme,
              ),
              NavigationDestination(
                icon: Icon(Icons.search_outlined, size: 22),
                selectedIcon: Icon(Icons.search, size: 22),
                label: 'Cari', // ponytail: clean 11pt label via theme,
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_cart_outlined, size: 22),
                selectedIcon: Icon(Icons.shopping_cart, size: 22),
                label: 'Keranjang', // ponytail: clean 11pt label via theme,
              ),
              NavigationDestination(
                icon: Icon(Icons.history_outlined, size: 22),
                selectedIcon: Icon(Icons.history, size: 22),
                label: 'Riwayat', // ponytail: clean 11pt label via theme,
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outlined, size: 22),
                selectedIcon: Icon(Icons.person, size: 22),
                label: 'Profil', // ponytail: clean 11pt label via theme,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Home content (catalog).
class _BuyerHomeView extends StatelessWidget {
  const _BuyerHomeView();

  @override
  Widget build(BuildContext context) {
    final catalog = Get.find<CatalogController>();
    return Obx(() {
      if (catalog.isLoading.value && catalog.shops.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (catalog.loadError.value != null) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(catalog.loadError.value!),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: catalog.init,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        );
      }
      if (catalog.shops.isEmpty) {
        return const Center(child: Text('Katalog kosong.'));
      }
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFC1E2FF),
                    Color(0xFFDDECFF),
                    Color(0xFFFFF8E8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selamat datang di Pasar Banten',
                    style: TextStyle(
                      color: Color(0xFF132C4A),
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Katalog UMKM lokal — data demo.',
                    style: TextStyle(color: Color(0xFF486078), fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Toko',
                    style: TextStyle(
                      color: Color(0xFF132C4A),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Color(0xFF486078)),
                  onPressed: catalog.init,
                  tooltip: 'Muat ulang katalog',
                ),
              ],
            ),
            if (catalog.locationDenied.value)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Izin lokasi ditolak. Daftar tampil tanpa urutan jarak.',
                  style: TextStyle(color: Color(0xFF486078), fontSize: 12),
                ),
              ),
            ...catalog.shops.map((shop) {
              final distance = catalog.distances[shop.id];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  title: Text(
                    shop.name,
                    style: const TextStyle(
                      color: Color(0xFF132C4A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '${shop.category} · ${shop.address}',
                    style: const TextStyle(
                      color: Color(0xFF486078),
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: distance != null
                      ? Text(
                          '${distance.toStringAsFixed(1)} km',
                          style: const TextStyle(
                            color: Color(0xFF125EAD),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        )
                      : const Icon(
                          Icons.chevron_right,
                          color: Color(0xFF486078),
                        ),
                  onTap: () =>
                      Get.toNamed(AppRoutes.shopDetail, arguments: shop),
                ),
              );
            }),
            const SizedBox(height: 12),
            const Text(
              'Produk Unggulan',
              style: TextStyle(
                color: Color(0xFF132C4A),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            ...catalog.products
                .take(5)
                .map(
                  (p) => ProductCard(
                    product: p,
                    shopName: catalog.shops
                        .where((s) => s.id == p.shopId)
                        .map((s) => s.name)
                        .firstOrNull,
                    onTap: () =>
                        Get.toNamed(AppRoutes.productDetail, arguments: p),
                  ),
                ),
          ],
        ),
      );
    });
  }
}
