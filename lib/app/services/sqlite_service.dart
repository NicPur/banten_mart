import 'dart:convert';

import 'package:sqflite/sqflite.dart';

class SQLiteService {
  Database? _db;
  static const _dbName = 'pasar_banten.db';

  Future<Database> get db async {
    if (_db != null) return _db!;
    final path = await _databasePath();
    _db = await openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onUpgrade: (db, from, _) async {
          if (from < 2) {
            // The original seeds assigned all five shops to the demo seller.
            for (var i = 2; i <= 5; i++) {
              await db.update(
                'cached_shops',
                {'ownerUid': 'demo-seller-$i'},
                where: 'id = ? AND ownerUid = ?',
                whereArgs: ['shop-demo-$i', 'demo-seller'],
              );
            }
          }
        },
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

  Future<Map<String, dynamic>?> fetchOwnedShop(String ownerUid) async {
    final d = await db;
    final rows = await d.query(
      'cached_shops',
      where: 'ownerUid = ?',
      whereArgs: [ownerUid],
      limit: 1,
    );
    return rows.firstOrNull;
  }

  Future<void> upsertShop(Map<String, dynamic> shop) async {
    final d = await db;
    await d.insert(
      'cached_shops',
      shop,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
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
      clauses.add('''(name LIKE ? OR category LIKE ? OR shopId IN (
        SELECT id FROM cached_shops WHERE name LIKE ? OR category LIKE ?
      ))''');
      args.addAll(List.filled(4, '%$nameQuery%'));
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

  Future<bool> addToCart({
    required String productId,
    required String shopId,
    required int quantity,
  }) async {
    final d = await db;
    if (quantity < 1) return false;
    return d.transaction((tx) async {
      const key = 'productId = ? AND shopId = ?';
      final args = [productId, shopId];
      final product = (await tx.query(
        'cached_products',
        where: 'id = ? AND shopId = ? AND isActive = 1',
        whereArgs: args,
        limit: 1,
      )).firstOrNull;
      if (product == null) return false;
      final existing = (await tx.query(
        'cart_items',
        where: key,
        whereArgs: args,
        limit: 1,
      )).firstOrNull;
      final next = (existing?['quantity'] as int? ?? 0) + quantity;
      if (next > (product['stock'] as int)) return false;
      final row = {
        'productId': productId,
        'shopId': shopId,
        'name': product['name'],
        'price': product['price'],
        'quantity': next,
      };
      if (existing == null) {
        await tx.insert('cart_items', row);
      } else {
        await tx.update('cart_items', row, where: key, whereArgs: args);
      }
      return true;
    });
  }

  Future<void> decreaseQty(String productId, String shopId) async {
    final d = await db;
    await d.transaction((tx) async {
      await tx.rawUpdate(
        'UPDATE cart_items SET quantity = quantity - 1 WHERE productId = ? AND shopId = ?',
        [productId, shopId],
      );
      await tx.delete(
        'cart_items',
        where: 'productId = ? AND shopId = ? AND quantity <= 0',
        whereArgs: [productId, shopId],
      );
    });
  }

  Future<void> removeItem(String productId, String shopId) async {
    final d = await db;
    await d.delete(
      'cart_items',
      where: 'productId = ? AND shopId = ?',
      whereArgs: [productId, shopId],
    );
  }

  /// Kosongkan seluruh keranjang (setelah checkout Firestore sukses).
  Future<void> clearCart() async {
    final d = await db;
    await d.delete('cart_items');
  }

  Future<List<String>> completeCheckout(String buyerUid) async {
    final d = await db;
    return d.transaction((tx) async {
      final cart = await tx.query('cart_items');
      final stores = <String, List<Map<String, Object?>>>{};
      for (final item in cart) {
        final amount = item['quantity'] as int;
        final updated = await tx.rawUpdate(
          '''
          UPDATE cached_products SET stock = stock - ?
          WHERE id = ? AND shopId = ? AND isActive = 1 AND stock >= ? AND price = ?
        ''',
          [amount, item['productId'], item['shopId'], amount, item['price']],
        );
        if (updated != 1) throw StateError('Stok atau harga produk berubah.');
        stores.putIfAbsent(item['shopId'] as String, () => []).add(item);
      }

      final now = DateTime.now();
      final ids = <String>[];
      for (final entry in stores.entries) {
        final shopId = entry.key;
        final shop = (await tx.query(
          'cached_shops',
          columns: ['name'],
          where: 'id = ?',
          whereArgs: [shopId],
          limit: 1,
        )).firstOrNull;
        final orderId = 'order-${now.microsecondsSinceEpoch}-${ids.length}';
        await tx.insert('orders', {
          'id': orderId,
          'shopId': shopId,
          'shopName': shop?['name'] ?? shopId,
          'buyerUid': buyerUid,
          'items': jsonEncode(entry.value),
          'total': entry.value.fold<int>(
            0,
            (sum, item) =>
                sum + (item['price'] as int) * (item['quantity'] as int),
          ),
          'status': 'selesai',
          'createdAt': now.toIso8601String(),
        });
        ids.add(orderId);
      }
      if (ids.isNotEmpty) await tx.delete('cart_items');
      return ids;
    });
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
