import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/seller_controller.dart';
import '../../models/product_model.dart';
import '../../routes/app_routes.dart';
import '../../services/image_service.dart';

/// Add / edit product form for the seller.
/// Opens as a new product when no argument is passed, or pre-filled when an
/// existing [ProductModel] is passed as the route argument.
class ProductEditPage extends StatefulWidget {
  const ProductEditPage({super.key});

  @override
  State<ProductEditPage> createState() => _ProductEditPageState();
}

class _ProductEditPageState extends State<ProductEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  String? _imagePath;
  bool _photoMissing = false;
  ProductModel? _editing;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (arg is ProductModel) {
      _editing = arg;
      _nameCtrl.text = arg.name;
      _priceCtrl.text = arg.price.toString();
      _stockCtrl.text = arg.stock.toString();
      _descCtrl.text = arg.description;
      _categoryCtrl.text = arg.category;
      _imagePath = arg.imagePath;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _descCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  /// Show the Material camera/gallery picker bottom sheet.
  Future<void> _pickImage({required bool preferCamera}) async {
    final data = await ImageService.pick(preferCamera: preferCamera);
    if (!mounted) return;
    if (data != null) {
      setState(() {
        _imagePath = data;
        _photoMissing = false;
      });
    } else {
      Get.snackbar(
        'Foto',
        'Gagal memilih foto. Kamera mungkin tidak tersedia.',
        snackPosition: SnackPosition.BOTTOM,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final seller = Get.find<SellerController>();
    final shop = seller.shop.value;
    if (shop == null) {
      Get.toNamed(AppRoutes.shopEdit);
      return;
    }
    if (_imagePath == null || _imagePath!.isEmpty) {
      if (mounted) setState(() => _photoMissing = true);
      return;
    }
    if (!mounted) return;
    final price = int.tryParse(_priceCtrl.text.trim()) ?? 0;
    final stock = int.tryParse(_stockCtrl.text.trim()) ?? 0;
    final product = ProductModel(
      id: _editing?.id ?? 'prod-${DateTime.now().microsecondsSinceEpoch}',
      shopId: _editing?.shopId ?? shop.id,
      name: _nameCtrl.text.trim(),
      price: price,
      stock: stock,
      category: _categoryCtrl.text.trim().toLowerCase(),
      description: _descCtrl.text.trim(),
      imagePath: _imagePath,
      isActive: _editing?.isActive ?? true,
    );
    final ok = await seller.saveProduct(product);
    if (ok && mounted) {
      if (_editing == null) {
        Get.toNamed(AppRoutes.productSuccess);
      } else {
        Get.back<void>();
      }
    }
  }

  Widget _buildPreviewImage(String path) {
    if (path.startsWith('data:image')) {
      final base64Str = path.split(',').last;
      return Image.memory(
        base64Decode(base64Str),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Icons.broken_image_outlined),
        ),
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.broken_image_outlined),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = _editing != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit Produk' : 'Tambah Produk')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final seller = Get.find<SellerController>();
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Photo picker
                GestureDetector(
                  onTap: () => _showPhotoSheet(),
                  child: Container(
                    height: 140,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F9FC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDCE7F1)),
                    ),
                    child: _imagePath != null && _imagePath!.isNotEmpty
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              _buildPreviewImage(_imagePath!),
                              const Positioned(
                                right: 8,
                                bottom: 8,
                                child: Badge(
                                  label: Text('Ganti'),
                                  backgroundColor: Colors.black54,
                                ),
                              ),
                            ],
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate,
                                size: 40,
                                color: Color(0xFF486078),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Pilih foto dari kamera atau galeri',
                                style: TextStyle(color: Color(0xFF486078)),
                              ),
                            ],
                          ),
                  ),
                ),
                if (_photoMissing)
                  Text(
                    'Pilih satu foto produk.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama produk *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Harga (Rp) *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final p = int.tryParse(v?.trim() ?? '');
                          if (p == null || p <= 0) {
                            return 'Harga harus lebih dari 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stok *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final s = int.tryParse(v?.trim() ?? '');
                          if (s == null || s < 0) return 'Stok minimal 0';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _categoryCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Kategori *',
                    hintText: 'kuliner, fashion, kerajinan, tani…',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Kategori wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi (opsional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                if (seller.error.value case final message?)
                  Text(
                    message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                FilledButton(
                  onPressed: seller.isBusy.value
                      ? null
                      : seller.shop.value == null
                          ? () => Get.toNamed(AppRoutes.shopEdit)
                          : _save,
                  child: seller.isBusy.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          seller.shop.value == null
                              ? 'Buat toko'
                              : editing
                                  ? 'Simpan perubahan'
                                  : 'Simpan produk',
                        ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  /// Show the Material camera/gallery picker bottom sheet.
  void _showPhotoSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera, color: Color(0xFF125EAD)),
            title: const Text('Ambil foto dari kamera'),
            subtitle: const Text('Butuh izin kamera'),
            onTap: () {
              Navigator.pop(context);
              _pickImage(preferCamera: true);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.photo_library, color: Color(0xFF125EAD)),
            title: const Text('Pilih dari galeri'),
            subtitle: const Text('Foto yang sudah ada'),
            onTap: () {
              Navigator.pop(context);
              _pickImage(preferCamera: false);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}