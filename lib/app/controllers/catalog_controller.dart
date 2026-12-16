import 'package:get/get.dart';

import '../models/product_model.dart';
import '../models/shop_model.dart';
import '../services/sqlite_service.dart';
import '../services/location_service.dart';

/// Catalog + search + GPS controller.
///
/// ponytail: reads from SQLite cache; swappable for Firestore next phase.
class CatalogController extends GetxController {
  final _sql = SQLiteService();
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

  /// Seed demo data once, then load catalog.
  Future<void> init({bool requestLocation = true}) async {
    if (isLoading.value) return;
    isLoading.value = true;
    loadError.value = null;
    try {
      await _sql.seedDemoData(
        shops: [
          1,
          2,
          3,
          4,
          5,
        ].map(ShopModel.demo).map((s) => s.toMap()).toList(),
        products: List.generate(20, (i) => ProductModel.demo(i).toMap()),
      );
      final shopRows = await _sql.fetchShops();
      final prodRows = await _sql.fetchProducts();
      shops.value = shopRows.map(ShopModel.fromMap).toList();
      products.value = prodRows.map(ProductModel.fromMap).toList();
      if (requestLocation) await _trySortShopsByDistance();
      loadError.value = null;
    } catch (e) {
      loadError.value = 'Gagal memuat katalog. $e';
    } finally {
      isLoading.value = false;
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
      final rows = await _sql.fetchProducts(
        nameQuery: query.isEmpty ? null : query,
        category: category,
        priceMin: priceMin,
        priceMax: priceMax,
      );
      final term = query.toLowerCase();
      final matches = (query.isEmpty && category == null)
          ? <ShopModel>[]
          : (await _sql.fetchShops())
                .map(ShopModel.fromMap)
                .where(
                  (shop) =>
                      (shop.name.toLowerCase().contains(term) ||
                          shop.category.toLowerCase().contains(term)) &&
                      (category == null || shop.category == category),
                )
                .toList();
      if (current != _searchVersion) return;
      foundProducts.value = rows.map(ProductModel.fromMap).toList();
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
    final rows = await _sql.fetchProducts(shopId: shopId);
    return rows.map(ProductModel.fromMap).toList();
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
