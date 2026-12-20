import 'package:get/get.dart';

import '../models/product_model.dart';
import '../models/shop_model.dart';
import '../services/buyer_firestore_service.dart';
import '../services/location_service.dart';
import '../services/sqlite_service.dart';

/// Catalog + search + GPS controller.
///
/// ponytail: katalog dibaca dari Firestore; hasil muat disinkronkan ke
/// cache SQLite (best-effort) supaya validasi keranjang lokal tetap jalan
/// untuk produk Firestore.
class CatalogController extends GetxController {
  CatalogController({BuyerFirestoreService? firestore, SQLiteService? sql})
    : _firestore = firestore ?? BuyerFirestoreService(),
      _sql = sql ?? SQLiteService();

  final BuyerFirestoreService _firestore;
  final SQLiteService _sql;
  final _loc = LocationService();

  var shops = RxList<ShopModel>([]);
  var products = RxList<ProductModel>([]);
  var isLoading = RxBool(false);
  var loadError = RxnString();
  var locationDenied = RxBool(false);
  final distances = <String, double>{}.obs;
  final foundProducts = Rxn<List<ProductModel>>();
  final foundShops = <ShopModel>[].obs;
  final searchLoading = false.obs;
  final searchError = RxnString();
  int _searchVersion = 0;

  /// Load catalog from Firestore, then sync into the local SQLite cache.
  Future<void> init({bool requestLocation = true}) async {
    if (isLoading.value) return;
    isLoading.value = true;
    loadError.value = null;
    try {
      shops.value = await _firestore.fetchShops();
      products.value = await _firestore.fetchProducts();
      await _syncLocalCache();
      if (requestLocation) await _trySortShopsByDistance();
      loadError.value = null;
    } catch (e) {
      loadError.value = 'Gagal memuat katalog. $e';
    } finally {
      isLoading.value = false;
    }
  }

  /// Best-effort: isi `cached_shops`/`cached_products` dari Firestore
  /// supaya `addToCart` SQLite (validasi stok dari cache) bekerja untuk
  /// produk Firestore. Pola sama dengan cache sync sisi penjual.
  Future<void> _syncLocalCache() async {
    try {
      for (final shop in shops) {
        await _sql.upsertShop(shop.toMap());
      }
      for (final product in products) {
        await _sql.upsertProduct(product.toMap());
      }
    } catch (_) {
      // Cache SQLite bersifat best-effort; katalog tidak boleh gagal karenanya.
    }
  }

  Future<void> _trySortShopsByDistance() async {
    locationDenied.value = false;
    distances.clear();
    final pos = await _loc.getCurrentPosition();
    if (pos == null) {
      locationDenied.value = _loc.locationDenied;
      // shops stay unsorted; UI shows a message
      return;
    }
    final sorted = LocationService.sortByDistance(
      shops.map((s) => s.toMap()).toList(),
      pos.latitude,
      pos.longitude,
    );
    shops.value = sorted.map(ShopModel.fromMap).toList();
    distances.assignAll({
      for (final shop in shops)
        shop.id: LocationService.haversineKm(
          pos.latitude,
          pos.longitude,
          shop.lat,
          shop.lng,
        ),
    });
  }

  /// Search + filter products by name, category, price range.
  Future<void> search({
    required String query,
    required String? category,
    required int? priceMin,
    required int? priceMax,
  }) async {
    final current = ++_searchVersion;
    searchLoading.value = true;
    searchError.value = null;
    try {
      if (priceMin != null && priceMax != null && priceMin > priceMax) {
        searchError.value = 'Harga minimum melebihi harga maksimum.';
        return;
      }
      final term = query.toLowerCase();
      final shopNameById = {for (final s in shops) s.id: s.name};
      final rows = products.where((product) {
        if (category != null && product.category != category) return false;
        if (priceMin != null && product.price < priceMin) return false;
        if (priceMax != null && product.price > priceMax) return false;
        if (term.isEmpty) return true;
        return product.name.toLowerCase().contains(term) ||
            product.category.toLowerCase().contains(term) ||
            (shopNameById[product.shopId]?.toLowerCase().contains(term) ??
                false);
      }).toList();
      final matches = (query.isEmpty && category == null)
          ? <ShopModel>[]
          : shops
                .where(
                  (shop) =>
                      (shop.name.toLowerCase().contains(term) ||
                          shop.category.toLowerCase().contains(term)) &&
                      (category == null || shop.category == category),
                )
                .toList();
      if (current != _searchVersion) return;
      foundProducts.value = rows;
      foundShops.assignAll(matches);
    } catch (_) {
      if (current == _searchVersion) {
        searchError.value = 'Pencarian gagal. Coba lagi.';
      }
    } finally {
      if (current == _searchVersion) searchLoading.value = false;
    }
  }

  /// Products belonging to a shop.
  Future<List<ProductModel>> productsForShop(String shopId) async {
    return _firestore.fetchShopProducts(shopId);
  }

  /// Distance from a shop to user's current position.
  Future<String?> distanceToShop(ShopModel shop) async {
    final known = distances[shop.id];
    if (known != null) return LocationService.formatDistance(known);
    final pos = await _loc.getCurrentPosition();
    if (pos == null) return null;
    final km = LocationService.haversineKm(
      pos.latitude,
      pos.longitude,
      shop.lat,
      shop.lng,
    );
    return LocationService.formatDistance(km);
  }

  static String formatRupiah(int value) => ProductModel.formatRupiah(value);
}
