import 'package:get/get.dart';

import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/shop_model.dart';
import '../models/user_model.dart';
import '../services/seller_firestore_service.dart';
import '../services/sqlite_service.dart';
import 'auth_controller.dart';

class SellerController extends GetxController {
  SellerController({
    SellerFirestoreService? firestore,
    SQLiteService? sql,
    UserModel? Function()? currentOwner,
  }) : _firestore = firestore ?? SellerFirestoreService(),
       _sql = sql ?? SQLiteService(),
       _currentOwner =
           currentOwner ?? (() => Get.find<AuthController>().user.value);

  final SellerFirestoreService _firestore;
  final SQLiteService _sql;
  final UserModel? Function() _currentOwner;

  final products = <ProductModel>[].obs;
  final orders = <OrderModel>[].obs;
  final shop = Rxn<ShopModel>();
  final isLoading = false.obs;
  final isBusy = false.obs;
  final error = RxnString();
  final ordersLoading = false.obs;
  final ordersError = RxnString();

  UserModel? get _owner => _currentOwner();

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      final owner = _owner;
      if (owner?.isSeller != true) {
        shop.value = null;
        products.clear();
        orders.clear();
        return;
      }
      final current = await _firestore.fetchOwnedShop(owner!.id);
      shop.value = current;
      if (current == null) {
        products.clear();
        orders.clear();
        return;
      }
      final remoteProducts = await _firestore.fetchShopProducts(current.id);
      products.value = remoteProducts;
      await _syncLocalCache(current, remoteProducts);
      await loadOrders();
    } catch (_) {
      error.value = 'Gagal memuat toko dari Firestore. Coba lagi.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadOrders() async {
    final current = shop.value;
    final owner = _owner;
    if (current == null || owner?.isSeller != true) {
      orders.clear();
      return;
    }
    ordersLoading.value = true;
    ordersError.value = null;
    try {
      orders.value = await _firestore.fetchShopOrders(current.id);
    } catch (_) {
      ordersError.value = 'Gagal memuat pesanan masuk dari Firestore. Coba lagi.';
    } finally {
      ordersLoading.value = false;
    }
  }

  Future<bool> updateOrderStatus(OrderModel order, String newStatus) async {
    final owned = shop.value;
    final owner = _owner;
    if (isBusy.value ||
        owned == null ||
        owner?.isSeller != true ||
        owned.ownerUid != owner?.id ||
        order.shopId != owned.id) {
      return false;
    }
    isBusy.value = true;
    ordersError.value = null;
    try {
      await _firestore.updateOrderStatus(order.id, newStatus);
      await loadOrders();
      return true;
    } catch (_) {
      ordersError.value = 'Status pesanan belum tersimpan. Coba lagi.';
      return false;
    } finally {
      isBusy.value = false;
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
    error.value = null;
    try {
      final existing = await _firestore.fetchOwnedShop(owner.id);
      final updated = ShopModel(
        id: existing?.id ?? 'shop-${owner.id}',
        ownerUid: owner.id,
        name: name,
        category: category,
        address: address,
        lat: lat,
        lng: lng,
        description: existing?.description ?? '',
      );
      await _firestore.upsertShop(updated);
      await load();
      return true;
    } catch (_) {
      error.value = 'Toko belum tersimpan ke Firestore. Coba lagi.';
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<bool> saveProduct(ProductModel product) async => _mutateProduct(
    product,
    writeRemote: (ownerUid) =>
        _firestore.upsertProduct(product, ownerUid: ownerUid),
    writeLocal: () => _sql.upsertProduct(product.toMap()),
  );

  Future<bool> toggleActive(ProductModel product) async {
    final toggled = ProductModel(
      id: product.id,
      shopId: product.shopId,
      name: product.name,
      price: product.price,
      stock: product.stock,
      category: product.category,
      description: product.description,
      imagePath: product.imagePath,
      isActive: !product.isActive,
    );
    return _mutateProduct(
      toggled,
      writeRemote: (ownerUid) =>
          _firestore.upsertProduct(toggled, ownerUid: ownerUid),
      writeLocal: () => _sql.upsertProduct(toggled.toMap()),
    );
  }

  Future<bool> deleteProduct(ProductModel product) => _mutateProduct(
    product,
    writeRemote: (_) => _firestore.deleteProduct(product.id),
    writeLocal: () => _sql.deleteProduct(product.id),
  );

  Future<bool> _mutateProduct(
    ProductModel product, {
    required Future<void> Function(String ownerUid) writeRemote,
    required Future<void> Function() writeLocal,
  }) async {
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
    error.value = null;
    try {
      final existing = await _firestore.fetchProductData(product.id);
      if (existing != null &&
          (existing['shopId'] != owned.id ||
              (existing['ownerUid'] != null &&
                  existing['ownerUid'] != owner!.id))) {
        return false;
      }
      await writeRemote(owner!.id);
      try {
        await writeLocal();
      } catch (_) {}
      await load();
      return true;
    } catch (_) {
      error.value = 'Perubahan produk belum tersimpan ke Firestore. Coba lagi.';
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> _syncLocalCache(
    ShopModel currentShop,
    List<ProductModel> remoteProducts,
  ) async {
    try {
      await _sql.upsertShop(currentShop.toMap());
      for (final product in remoteProducts) {
        await _sql.upsertProduct(product.toMap());
      }
    } catch (_) {

    }
  }
}
