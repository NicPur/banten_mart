import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/seller_controller.dart';
import '../../services/location_service.dart';

class ShopEditPage extends StatefulWidget {
  const ShopEditPage({super.key});

  @override
  State<ShopEditPage> createState() => _ShopEditPageState();
}

class _ShopEditPageState extends State<ShopEditPage> {
  final _form = GlobalKey<FormState>();
  final _seller = Get.find<SellerController>();
  final _name = TextEditingController();
  final _category = TextEditingController();
  final _address = TextEditingController();
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    final shop = _seller.shop.value;
    if (shop == null) return;
    _name.text = shop.name;
    _category.text = shop.category;
    _address.text = shop.address;
    _lat.text = shop.lat.toString();
    _lng.text = shop.lng.toString();
  }

  @override
  void dispose() {
    for (final controller in [_name, _category, _address, _lat, _lng]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _coordinate(String? value) =>
      double.tryParse((value ?? '').trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final saved = await _seller.saveShop(
      name: _name.text.trim(),
      category: _category.text.trim().toLowerCase(),
      address: _address.text.trim(),
      lat: _coordinate(_lat.text)!,
      lng: _coordinate(_lng.text)!,
    );
    if (saved && mounted) Get.back<void>();
  }

  Future<void> _useLocation() async {
    setState(() => _locating = true);
    final position = await LocationService().getCurrentPosition();
    if (!mounted) return;
    setState(() => _locating = false);
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Lokasi tidak tersedia. Isi koordinat toko secara manual.',
          ),
        ),
      );
      return;
    }
    _lat.text = position.latitude.toStringAsFixed(6);
    _lng.text = position.longitude.toStringAsFixed(6);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        _seller.shop.value == null ? 'Buat toko' : 'Edit profil toko',
      ),
    ),
    body: SafeArea(
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Profil toko demo'),
            const SizedBox(height: 16),
            _field('Nama toko', _name),
            _field('Kategori UMKM', _category),
            _field('Alamat lengkap', _address),
            _field('Latitude', _lat, limit: 90),
            _field('Longitude', _lng, limit: 180),
            OutlinedButton.icon(
              onPressed: _locating ? null : _useLocation,
              icon: const Icon(Icons.location_on_outlined),
              label: Text(
                _locating ? 'Mencari lokasi…' : 'Gunakan lokasi perangkat',
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_seller.error.value case final message?)
                    Text(
                      message,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  FilledButton(
                    onPressed: _seller.isBusy.value ? null : _save,
                    child: Text(
                      _seller.isBusy.value ? 'Menyimpan…' : 'Simpan toko',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _field(
    String label,
    TextEditingController controller, {
    int? limit,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      keyboardType: limit == null
          ? TextInputType.text
          : const TextInputType.numberWithOptions(decimal: true, signed: true),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (limit == null) {
          return (value ?? '').trim().isEmpty ? '$label wajib diisi.' : null;
        }
        final number = _coordinate(value);
        return number == null || !number.isFinite || number.abs() > limit
            ? 'Masukkan nilai antara −$limit dan $limit.'
            : null;
      },
    ),
  );
}
