import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../models/product_model.dart';

import '../../controllers/catalog_controller.dart';
import '../widgets/list_state_view.dart';
import '../widgets/product_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _queryCtrl = TextEditingController();
  String? _category;
  int? _priceMin;
  int? _priceMax;

  @override
  void initState() {
    super.initState();
    // Ensure catalog is loaded when user lands on Search tab directly.
    final catalog = Get.find<CatalogController>();
    if (catalog.products.isEmpty && !catalog.isLoading.value) {
      catalog.init();
    }
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  static const _categories = [
    'kuliner',
    'fashion',
    'kerajinan',
    'tani',
    'kriya',
  ];

  void _applyFilters() {
    final catalog = Get.find<CatalogController>();
    catalog.search(
      query: _queryCtrl.text.trim(),
      category: _category,
      priceMin: _priceMin,
      priceMax: _priceMax,
    );
  }

  void _clearFilters() {
    _category = null;
    _priceMin = null;
    _priceMax = null;
    _queryCtrl.clear();
    final catalog = Get.find<CatalogController>();
    catalog.search(query: '', category: null, priceMin: null, priceMax: null);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = Get.find<CatalogController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencarian'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            tooltip: 'Hapus filter',
            onPressed: _clearFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _queryCtrl,
                        decoration: InputDecoration(
                          hintText: 'Cari produk, toko, atau kategori…',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onSubmitted: (_) => _applyFilters(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _applyFilters,
                      child: const Text('Cari'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        value: _category,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Semua'),
                          ),
                          for (final c in _categories)
                            DropdownMenuItem(value: c, child: Text(c)),
                        ],
                        onChanged: (v) => setState(() => _category = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<int?>(
                        value: _priceMin,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Min (Rp)',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('—')),
                          for (final p in [10000, 25000, 50000, 100000])
                            DropdownMenuItem(
                              value: p,
                              child: Text(ProductModel.formatRupiah(p)),
                            ),
                        ],
                        onChanged: (v) => setState(() => _priceMin = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<int?>(
                        value: _priceMax,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Maks (Rp)',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('—')),
                          for (final p in [50000, 100000, 200000, 500000])
                            DropdownMenuItem(
                              value: p,
                              child: Text(ProductModel.formatRupiah(p)),
                            ),
                        ],
                        onChanged: (v) => setState(() => _priceMax = v),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Obx(
              () => ListStateView(
                loading: catalog.isLoading.value,
                error: catalog.loadError.value,
                onRetry: catalog.refresh,
                items: catalog.products,
                emptyMessage: 'Produk tidak ditemukan.',
                builder: (context, products) {
                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: products.length,
                    itemBuilder: (_, i) {
                      final p = products[i];
                      final shop = catalog.shops
                          .where((s) => s.id == p.shopId)
                          .firstOrNull;
                      return ProductCard(
                        product: p,
                        shopName: shop?.name,
                        onTap: () =>
                            Get.toNamed(AppRoutes.productDetail, arguments: p),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
