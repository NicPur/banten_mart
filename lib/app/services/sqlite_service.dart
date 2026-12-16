import 'package:sqflite/sqflite.dart';

/// SQLite service for the Pasar Banten demo.
///
/// ponytail: demo uses sqflite_common_ffi so it runs without Android on host;
/// on device the real sqflite plugin is used. Swappable for Firebase next phase.
class SQLiteService {
  Database? _db;
  static const _dbName = 'pasar_banten.db';

  /// Whether we should use the FFI backend (non-Android, e.g. desktop test).
  // ponytail: FFI path removed; Android-only build uses real sqflite plugin.

  Future<Database> get db async {
    if (_db != null) return _db!;
    final path = await _databasePath();
    _db = await openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
          CREATE TABLE IF NOT EXISTS cached_shops (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            address TEXT NOT NULL,
            lat REAL NOT NULL,
            lng REAL NOT NULL,
            ownerUid TEXT,
            description TEXT DEFAULT ''
          )
        ''');
          await db.execute('''
          CREATE TABLE IF NOT EXISTS cached_products (
            id TEXT PRIMARY KEY,
            shopId TEXT NOT NULL,
            name TEXT NOT NULL,
            price INTEGER NOT NULL,
            stock INTEGER NOT NULL,
            category TEXT NOT NULL,
            description TEXT DEFAULT '',
            imagePath TEXT,
            isActive INTEGER NOT NULL DEFAULT 1
          )
        ''');
          await db.execute('''
          CREATE TABLE IF NOT EXISTS cart_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            productId TEXT NOT NULL,
            shopId TEXT NOT NULL,
            name TEXT NOT NULL,
            price INTEGER NOT NULL,
            quantity INTEGER NOT NULL DEFAULT 1,
            UNIQUE(productId, shopId)
          )
        ''');
          await db.execute('''
          CREATE TABLE IF NOT EXISTS orders (
            id TEXT PRIMARY KEY,
            shopId TEXT NOT NULL,
            shopName TEXT NOT NULL,
            buyerUid TEXT NOT NULL,
            items TEXT NOT NULL,
            total INTEGER NOT NULL,
            status TEXT NOT NULL DEFAULT 'selesai',
            createdAt TEXT NOT NULL
          )
        ''');
        },
      ),
    );
    return _db!;
  }

  Future<String> _databasePath() async {
    final databasesPath = await getDatabasesPath();
    return '$databasesPath/$_dbName';
  }

  // ---- Seed demo data (once) ----
  Future<void> seedDemoData({
    required List<Map<String, dynamic>> shops,
    required List<Map<String, dynamic>> products,
  }) async {
    final d = await db;
    final shopCount = await d.query(
      'cached_shops',
      columns: ['COUNT(id) AS c'],
    );
    if (shopCount.isNotEmpty && (shopCount[0]['c'] as int) > 0) {
      return; // already seeded
    }
    final batch = d.batch();
    for (final s in shops) {
      batch.insert(
        'cached_shops',
        s,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    for (final p in products) {
      batch.insert(
        'cached_products',
        p,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit();
  }

  // ---- Shops ----
  Future<List<Map<String, dynamic>>> fetchShops() async {
    final d = await db;
    return d.query('cached_shops');
  }

  Future<Map<String, dynamic>?> fetchShop(String id) async {
    final d = await db;
    final rows = await d.query(
      'cached_shops',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : rows.first;
  }

  // ---- Products ----
  Future<List<Map<String, dynamic>>> fetchProducts({
    String? shopId,
    String? nameQuery,
    String? category,
    int? priceMin,
    int? priceMax,
    bool activeOnly = true,
  }) async {
    final d = await db;
    final clauses = <String>[];
    final args = <Object>[];
    if (activeOnly) clauses.add('isActive = 1');
    if (shopId != null) {
      clauses.add('shopId = ?');
      args.add(shopId);
    }
    if (nameQuery != null && nameQuery.isNotEmpty) {
      clauses.add('name LIKE ?');
      args.add('%$nameQuery%');
    }
    if (category != null) {
      clauses.add('category = ?');
      args.add(category);
    }
    if (priceMin != null) {
      clauses.add('price >= ?');
      args.add(priceMin);
    }
    if (priceMax != null) {
      clauses.add('price <= ?');
      args.add(priceMax);
    }
    final where = clauses.isEmpty ? null : clauses.join(' AND ');
    final whereArgs = clauses.isEmpty ? null : args;
    return d.query('cached_products', where: where, whereArgs: whereArgs);
  }

  Future<Map<String, dynamic>?> fetchProduct(String id) async {
    final d = await db;
    final rows = await d.query(
      'cached_products',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> upsertProduct(Map<String, dynamic> data) async {
    final d = await db;
    await d.insert(
      'cached_products',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteProduct(String id) async {
    final d = await db;
    await d.delete('cached_products', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Cart ----
  Future<List<Map<String, dynamic>>> fetchCart() async {
    final d = await db;
    return d.query('cart_items');
  }

  Future<void> addToCart({
    required String productId,
    required String shopId,
    required String name,
    required int price,
  }) async {
    final d = await db;
    await d.rawInsert(
      '''
      INSERT INTO cart_items (productId, shopId, name, price, quantity)
      VALUES (?, ?, ?, ?, 1)
      ON CONFLICT(productId, shopId)
      DO UPDATE SET quantity = quantity + 1
      ''',
      [productId, shopId, name, price],
    );
  }

  Future<void> decreaseQty(String productId, String shopId) async {
    final d = await db;
    await d.rawUpdate(
      'UPDATE cart_items SET quantity = quantity - 1 WHERE productId = ? AND shopId = ?',
      [productId, shopId],
    );
    await d.delete(
      'cart_items',
      where: 'productId = ? AND shopId = ? AND quantity <= 0',
      whereArgs: [productId, shopId],
    );
  }

  Future<void> removeItem(String productId, String shopId) async {
    final d = await db;
    await d.delete(
      'cart_items',
      where: 'productId = ? AND shopId = ?',
      whereArgs: [productId, shopId],
    );
  }

  Future<void> clearCart() async {
    final d = await db;
    await d.delete('cart_items');
  }

  // ---- Orders ----
  Future<void> insertOrder(Map<String, dynamic> order) async {
    final d = await db;
    await d.insert('orders', order);
  }

  Future<List<Map<String, dynamic>>> fetchOrdersForBuyer(
    String buyerUid,
  ) async {
    final d = await db;
    final rows = await d.query(
      'orders',
      where: 'buyerUid = ?',
      whereArgs: [buyerUid],
      orderBy: 'createdAt DESC',
    );
    return rows;
  }
}
