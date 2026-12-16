import 'package:get/get.dart';

import '../models/product_model.dart';
import '../models/shop_model.dart';
import '../services/sqlite_service.dart';

/// Seller CRUD controller: manage own products.
///
/// ponytail: demo seller owns all seeded demo products; in real Firebase
/// ownership is enforced by Firestore rules (`ownerUid` match).
class SellerController extends GetxController {
  final _sql = SQLiteService();

  var products = RxList<ProductModel>([]);
  var shop = Rxn<ShopModel>();
  var isLoading = RxBool(false);
  var isBusy = RxBool(false);
  var error = RxnString();

  Future<void> load({required String ownerUid}) async {
    isLoading.value = true;
    error.value = null;
    update();
    try {
      final shopRows = await _sql.fetchShops();
      shop.value = shopRows.map(ShopModel.fromMap).first;

      final rows = await _sql.fetchProducts(activeOnly: false);
      products.value = rows
          .where((r) => r['isActive'] == 1)
          .map(ProductModel.fromMap)
          .toList();
    } catch (e) {
      error.value = 'Gagal memuat produk. $e';
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Future<bool> saveProduct(ProductModel product) async {
    isBusy.value = true;
    update();
    try {
      await _sql.upsertProduct(product.toMap());
      await load(ownerUid: product.shopId);
      update();
      return true;
    } catch (e) {
      error.value = 'Gagal menyimpan produk. $e';
      update();
      return false;
    } finally {
      isBusy.value = false;
      update();
    }
  }

  /// Toggle active/inactive.
  Future<void> toggleActive(ProductModel product) async {
    isBusy.value = true;
    update();
    await _sql.upsertProduct(
      product.copyWithIsActive(product.isActive).toMap(),
    );
    await load(ownerUid: product.shopId);
  }

  /// Delete a product.
  Future<void> deleteProduct(ProductModel product) async {
    isBusy.value = true;
    update();
    await _sql.deleteProduct(product.id);
    await load(ownerUid: product.shopId);
  }
}

// Helper for toggling active state.
extension on ProductModel {
  ProductModel copyWithIsActive(bool isActive) => ProductModel(
    id: id,
    shopId: shopId,
    name: name,
    price: price,
    stock: stock,
    category: category,
    description: description,
    imagePath: imagePath,
    isActive: isActive,
  );
}
