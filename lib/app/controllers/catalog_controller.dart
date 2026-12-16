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
  var distanceKm = RxnDouble(); // distance to first shop, if GPS available

  /// Seed demo data once, then load catalog.
  Future<void> init() async {
    await _sql.seedDemoData(
      shops: [1, 2, 3, 4, 5].map(ShopModel.demo).map((s) => s.toMap()).toList(),
      products: List.generate(20, (i) => ProductModel.demo(i).toMap()),
    );
    await refresh();
  }

  Future<void> refresh() async {
    isLoading.value = true;
    loadError.value = null;
    update();
    try {
      final shopRows = await _sql.fetchShops();
      final prodRows = await _sql.fetchProducts();
      shops.value = shopRows.map(ShopModel.fromMap).toList();
      products.value = prodRows.map(ProductModel.fromMap).toList();
      await _trySortShopsByDistance();
      loadError.value = null;
    } catch (e) {
      loadError.value = 'Gagal memuat katalog. $e';
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Future<void> _trySortShopsByDistance() async {
    locationDenied.value = false;
    distanceKm.value = null;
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
    if (shops.isNotEmpty) {
      distanceKm.value = LocationService.haversineKm(
        pos.latitude,
        pos.longitude,
        shops.first.lat,
        shops.first.lng,
      );
    }
  }

  /// Search + filter products by name, category, price range.
  Future<void> search({
    required String query,
    required String? category,
    required int? priceMin,
    required int? priceMax,
  }) async {
    isLoading.value = true;
    update();
    try {
      final rows = await _sql.fetchProducts(
        nameQuery: query.isEmpty ? null : query,
        category: category,
        priceMin: priceMin,
        priceMax: priceMax,
      );
      products.value = rows.map(ProductModel.fromMap).toList();
    } finally {
      isLoading.value = false;
      update();
    }
  }

  /// Products belonging to a shop.
  Future<List<ProductModel>> productsForShop(String shopId) async {
    final rows = await _sql.fetchProducts(shopId: shopId);
    return rows.map(ProductModel.fromMap).toList();
  }

  /// Distance from a shop to user's current position.
  Future<String?> distanceToShop(ShopModel shop) async {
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
