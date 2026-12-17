import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../controllers/catalog_controller.dart';
import '../../models/product_model.dart';
import '../../models/shop_model.dart';
import '../../routes/app_routes.dart';
import '../widgets/list_state_view.dart';
import '../widgets/product_card.dart';

typedef _Filters = ({String? category, int? min, int? max});
const _noFilters = (category: null, min: null, max: null);
const _ink = Color(0xFF132C4A);
const _muted = Color(0xFF486078);
const _blue = Color(0xFF125EAD);
const _sky = Color(0xFFE4F2FF);
const _edge = Color(0xFFDCE7F1);

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _catalog = Get.find<CatalogController>();
  final _query = TextEditingController();
  _Filters _filters = _noFilters;
  Timer? _typing;

  @override
  void initState() {
    super.initState();
    if (_catalog.products.isEmpty && !_catalog.isLoading.value) {
      _catalog.init();
    }
  }

  @override
  void dispose() {
    _typing?.cancel();
    _query.dispose();
    super.dispose();
  }

  bool get _isSearching =>
      _query.text.trim().isNotEmpty || _filters != _noFilters;

  void _search() {
    _typing?.cancel();
    _catalog.search(
      query: _query.text.trim(),
      category: _filters.category,
      priceMin: _filters.min,
      priceMax: _filters.max,
    );
  }

  void _onQueryChanged(String _) {
    setState(() {});
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 280), _search);
  }

  void _setFilters(_Filters filters) {
    setState(() => _filters = filters);
    _search();
  }

  Future<void> _openFilters() async {
    FocusScope.of(context).unfocus();
    final categories = <String>{
      'kuliner',
      'kerajinan',
      'fashion',
      'sembako',
      'tani',
      'kriya',
      ..._catalog.products.map(
        (product) => product.category.trim().toLowerCase(),
      ),
      ..._catalog.shops.map((shop) => shop.category.trim().toLowerCase()),
    }..remove('');
    final next = await showModalBottomSheet<_Filters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFFFFFCF6),
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (_) => _FilterSheet(initial: _filters, categories: categories),
    );
    if (mounted && next != null) _setFilters(next);
  }

  @override
  Widget build(BuildContext context) {
    final priceActive = _filters.min != null || _filters.max != null;
    final count = (_filters.category == null ? 0 : 1) + (priceActive ? 1 : 0);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pencarian',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _query,
                          textInputAction: TextInputAction.search,
                          onChanged: _onQueryChanged,
                          onSubmitted: (_) => _search(),
                          decoration: InputDecoration(
                            hintText: 'Cari produk atau toko',
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: _blue,
                            ),
                            suffixIcon: _query.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Hapus kata kunci',
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () {
                                      setState(_query.clear);
                                      _search();
                                    },
                                  ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 16,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(color: _edge),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(
                                color: _blue,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: _openFilters,
                        icon: Badge(
                          isLabelVisible: count > 0,
                          label: Text('$count'),
                          backgroundColor: _blue,
                          child: const Icon(Icons.tune_rounded, size: 20),
                        ),
                        label: const Text('Filter'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _blue,
                          backgroundColor: count > 0 ? _sky : Colors.white,
                          minimumSize: const Size(48, 54),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          side: BorderSide(color: count > 0 ? _blue : _edge),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (count > 0) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (_filters.category case final category?)
                          InputChip(
                            label: Text(_titleCase(category)),
                            deleteButtonTooltipMessage: 'Hapus filter kategori',
                            backgroundColor: _sky,
                            onDeleted: () => _setFilters((
                              category: null,
                              min: _filters.min,
                              max: _filters.max,
                            )),
                          ),
                        if (priceActive)
                          InputChip(
                            label: Text(_priceLabel(_filters)),
                            deleteButtonTooltipMessage: 'Hapus filter harga',
                            backgroundColor: _sky,
                            onDeleted: () => _setFilters((
                              category: _filters.category,
                              min: null,
                              max: null,
                            )),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                final searching = _isSearching;
                final shops = searching ? _catalog.foundShops : <ShopModel>[];
                final products = searching
                    ? (_catalog.foundProducts.value ?? _catalog.products)
                    : _catalog.products;
                return ListStateView<Object>(
                  loading: searching
                      ? _catalog.searchLoading.value
                      : _catalog.isLoading.value,
                  error: searching
                      ? _catalog.searchError.value
                      : _catalog.loadError.value,
                  onRetry: searching ? _search : _catalog.init,
                  emptyMessage:
                      'Belum ada hasil. Coba kata kunci atau filter lain.',
                  items: [
                    if (shops.isNotEmpty) ...[
                      'Toko (${shops.length})',
                      ...shops,
                    ],
                    if (products.isNotEmpty) ...[
                      'Produk (${products.length})',
                      ...products,
                    ],
                  ],
                  builder: (context, results) => ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 18),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: results.length,
                    itemBuilder: (_, index) => switch (results[index]) {
                      final String label => Padding(
                        padding: const EdgeInsets.only(top: 12, bottom: 6),
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 17,
                            color: _ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      final ShopModel shop => Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.storefront_outlined,
                            color: _blue,
                          ),
                          title: Text(shop.name),
                          subtitle: Text(_titleCase(shop.category)),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: _muted,
                          ),
                          onTap: () => Get.toNamed(
                            AppRoutes.shopDetail,
                            arguments: shop,
                          ),
                        ),
                      ),
                      final ProductModel product => ProductCard(
                        key: ValueKey(product.id),
                        product: product,
                        shopName: _catalog.shops
                            .where((s) => s.id == product.shopId)
                            .firstOrNull
                            ?.name,
                        onTap: () => Get.toNamed(
                          AppRoutes.productDetail,
                          arguments: product,
                        ),
                      ),
                      _ => const SizedBox.shrink(),
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

String _titleCase(String category) => category.isEmpty
    ? category
    : '${category[0].toUpperCase()}${category.substring(1)}';

String _priceLabel(_Filters filter) {
  final (min: min, max: max, category: _) = filter;
  return switch ((min, max)) {
    (final int a, final int b) =>
      '${ProductModel.formatRupiah(a)}–${ProductModel.formatRupiah(b)}',
    (final int a, null) => 'Dari ${ProductModel.formatRupiah(a)}',
    (null, final int b) => 'Hingga ${ProductModel.formatRupiah(b)}',
    _ => 'Semua harga',
  };
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial, required this.categories});
  final _Filters initial;
  final Set<String> categories;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String? _category = widget.initial.category;
  late final _min = TextEditingController(text: widget.initial.min?.toString());
  late final _max = TextEditingController(text: widget.initial.max?.toString());
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _apply() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, (
      category: _category,
      min: int.tryParse(_min.text),
      max: int.tryParse(_max.text),
    ));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Filter pencarian',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kategori',
                        style: TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 2,
                        children: [
                          for (final category in <String?>[
                            null,
                            ...widget.categories,
                          ])
                            ChoiceChip(
                              label: Text(
                                category == null
                                    ? 'Semua kategori'
                                    : _titleCase(category),
                              ),
                              selected: _category == category,
                              selectedColor: _sky,
                              backgroundColor: Colors.white,
                              onSelected: (_) =>
                                  setState(() => _category = category),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Rentang harga',
                        style: TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _priceField('Minimum', _min)),
                          const SizedBox(width: 10),
                          Expanded(child: _priceField('Maksimum', _max)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Kosongkan batas yang tidak diperlukan.',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () {
                    setState(() => _category = null);
                    _min.clear();
                    _max.clear();
                    _form.currentState?.validate();
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(88, 48),
                  ),
                  child: const Text('Reset'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _apply,
                    child: const Text('Terapkan filter'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _priceField(String label, TextEditingController controller) =>
      TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: label,
          prefixText: 'Rp ',
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
          errorMaxLines: 3,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return null;
          final price = int.tryParse(value);
          if (price == null) return 'Harga terlalu besar';
          final min = int.tryParse(_min.text);
          return controller == _max && min != null && price < min
              ? 'Di bawah harga minimum'
              : null;
        },
      );
}
