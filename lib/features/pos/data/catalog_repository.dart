import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/db/db_schema.dart';
import '../model/category.dart';
import '../model/product.dart';

class CatalogRepository {
  CatalogRepository(this._db);

  final Database _db;

  Future<List<Category>> fetchCategories() async {
    final rows = await _db.query(
      DbSchema.tableCategories,
      orderBy: 'created_at DESC',
    );
    return rows
        .map((row) => Category(
              id: row['id'] as int,
              name: row['name'] as String,
              colorHex: row['color_hex'] as String,
            ))
        .toList();
  }

  Future<List<Product>> fetchProducts({
    int? categoryId,
    String? search,
  }) async {
    final whereClauses = <String>['is_active = 1'];
    final whereArgs = <Object?>[];
    if (categoryId != null) {
      whereClauses.add('category_id = ?');
      whereArgs.add(categoryId);
    }
    if (search != null && search.trim().isNotEmpty) {
      whereClauses.add('name LIKE ?');
      whereArgs.add('%${search.trim()}%');
    }
    final rows = await _db.query(
      DbSchema.tableProducts,
      where: whereClauses.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'sold_count DESC, created_at DESC',
    );
    return rows
        .map((row) => Product(
              id: row['id'] as int,
              name: row['name'] as String,
              price: row['price'] as int,
              categoryId: row['category_id'] as int,
              isActive: (row['is_active'] as int) == 1,
              createdAt: row['created_at'] as int,
              soldCount: row['sold_count'] as int,
            ))
        .toList();
  }

  Future<int> createCategory({
    required String name,
    required String colorHex,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _db.insert(DbSchema.tableCategories, {
      'name': name,
      'color_hex': colorHex,
      'created_at': now,
    });
  }

  Future<void> updateCategory({
    required int id,
    required String name,
    required String colorHex,
  }) async {
    await _db.update(
      DbSchema.tableCategories,
      {
        'name': name,
        'color_hex': colorHex,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> createProduct({
    required String name,
    required int price,
    required int categoryId,
    required bool isActive,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _db.insert(DbSchema.tableProducts, {
      'name': name,
      'price': price,
      'category_id': categoryId,
      'is_active': isActive ? 1 : 0,
      'created_at': now,
    });
  }

  Future<void> updateProduct({
    required int id,
    required String name,
    required int price,
    required int categoryId,
    required bool isActive,
  }) async {
    await _db.update(
      DbSchema.tableProducts,
      {
        'name': name,
        'price': price,
        'category_id': categoryId,
        'is_active': isActive ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
