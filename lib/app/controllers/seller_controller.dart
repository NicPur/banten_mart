import 'package:get/get.dart';

import '../models/product_model.dart';
import '../models/shop_model.dart';
import '../models/user_model.dart';
import '../services/sqlite_service.dart';
import 'auth_controller.dart';

class SellerController extends GetxController {
  final _sql = SQLiteService();
  final products = <ProductModel>[].obs;
  final shop = Rxn<ShopModel>();
  final isLoading = false.obs;
  final isBusy = false.obs;
  final error = RxnString();

  UserModel? get _owner => Get.find<AuthController>().user.value;

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      final owner = _owner;
      final row = owner?.isSeller == true
          ? await _sql.fetchOwnedShop(owner!.id)
          : null;
      final current = row == null ? null : ShopModel.fromMap(row);
      shop.value = current;
      products.value = current == null
          ? []
          : (await _sql.fetchProducts(
              shopId: current.id,
              activeOnly: false,
            )).map(ProductModel.fromMap).toList();
    } catch (_) {
      error.value = 'Gagal memuat toko. Coba lagi.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveShop({
    required String name,
    required String category,
    required String address,
    required double lat,
    required double lng,
  }) async {
    final owner = _owner;
    if (isBusy.value || owner == null || !owner.isSeller) return false;
    isBusy.value = true;
    try {
      final existing = await _sql.fetchOwnedShop(owner.id);
      final updated = ShopModel(
        id: existing?['id'] as String? ?? 'shop-${owner.id}',
        ownerUid: owner.id,
        name: name,
        category: category,
        address: address,
        lat: lat,
        lng: lng,
        description: existing?['description'] as String? ?? '',
      );
      await _sql.upsertShop(updated.toMap());
      await load();
      return true;
    } catch (_) {
      error.value = 'Toko belum tersimpan. Coba lagi.';
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<bool> saveProduct(ProductModel product) async =>
      _mutateProduct(product, () => _sql.upsertProduct(product.toMap()));

  Future<bool> toggleActive(ProductModel product) async => _mutateProduct(
    product,
    () => _sql.upsertProduct({
      ...product.toMap(),
      'isActive': product.isActive ? 0 : 1,
    }),
  );

  Future<bool> deleteProduct(ProductModel product) =>
      _mutateProduct(product, () => _sql.deleteProduct(product.id));

  Future<bool> _mutateProduct(
    ProductModel product,
    Future<void> Function() write,
  ) async {
    final owned = shop.value;
    final owner = _owner;
    if (isBusy.value ||
        owned == null ||
        owner?.isSeller != true ||
        owned.ownerUid != owner?.id ||
        product.shopId != owned.id) {
      return false;
    }
    isBusy.value = true;
    try {
      final existing = await _sql.fetchProduct(product.id);
      if (existing != null && existing['shopId'] != owned.id) return false;
      await write();
      await load();
      return true;
    } catch (_) {
      error.value = 'Perubahan produk belum tersimpan. Coba lagi.';
      return false;
    } finally {
      isBusy.value = false;
    }
  }
}
