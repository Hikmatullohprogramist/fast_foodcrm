import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../security/pin_hasher.dart';
import 'db_schema.dart';

class AppDatabase {
  Database? _db;
  String? _dbPath;

  Future<void> init() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    _db = await _open();
    await _seedUsersIfNeeded();
    await _seedCatalogIfNeeded();
  }

  Database get db {
    final database = _db;
    if (database == null) {
      throw StateError('Database has not been initialized.');
    }
    return database;
  }

  Future<Database> _open() async {
    final dir = await getApplicationSupportDirectory();
    final path = p.join(dir.path, DbSchema.dbName);
    _dbPath = path;
    return databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: DbSchema.dbVersion,
        onCreate: (db, version) async {
          await db.execute(DbSchema.createUsers);
          await db.execute(DbSchema.createSessions);
          await db.execute(DbSchema.createCategories);
          await db.execute(DbSchema.createProducts);
          await db.execute(DbSchema.createSales);
          await db.execute(DbSchema.createSaleItems);
          await db.execute(DbSchema.createTelegramQueue);
          await db.execute(DbSchema.createReceiptSettings);
          await db.execute(DbSchema.createTelegramSettings);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute(
              "ALTER TABLE ${DbSchema.tableSales} "
              "ADD COLUMN delivery_type TEXT NOT NULL DEFAULT 'pickup'",
            );
            await db.execute(
              "ALTER TABLE ${DbSchema.tableSales} "
              'ADD COLUMN customer_phone TEXT',
            );
            await db.execute(
              "ALTER TABLE ${DbSchema.tableSales} "
              'ADD COLUMN customer_address TEXT',
            );
          }
          if (oldVersion < 3) {
            await db.execute(DbSchema.createReceiptSettings);
          }
          if (oldVersion < 4) {
            await db.execute(DbSchema.createTelegramSettings);
          }
        },
      ),
    );
  }

  String get dbPath {
    final path = _dbPath;
    if (path == null) {
      throw StateError('Database path is not initialized.');
    }
    return path;
  }

  Future<void> close() async {
    final database = _db;
    if (database != null) {
      await database.close();
      _db = null;
    }
  }

  Future<void> backupTo(String targetPath) async {
    await close();
    final source = File(dbPath);
    await source.copy(targetPath);
    _db = await _open();
  }

  Future<void> restoreFrom(String sourcePath) async {
    await close();
    final source = File(sourcePath);
    if (!source.existsSync()) {
      throw StateError('Backup file not found.');
    }
    final target = File(dbPath);
    await source.copy(target.path);
    _db = await _open();
  }

  Future<void> _seedUsersIfNeeded() async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DbSchema.tableUsers}',
    );
    final count = (result.first['count'] as int?) ?? 0;
    if (count > 0) {
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert(DbSchema.tableUsers, {
      'name': 'Admin',
      'role': 'admin',
      'pin_hash': PinHasher.hash('0000'),
      'created_at': now,
    });
    await db.insert(DbSchema.tableUsers, {
      'name': 'Oshpaz',
      'role': 'cashier',
      'pin_hash': PinHasher.hash('1111'),
      'created_at': now,
    });
  }

  Future<void> _seedCatalogIfNeeded() async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DbSchema.tableCategories}',
    );
    final count = (result.first['count'] as int?) ?? 0;
    if (count > 0) {
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final lavashId = await db.insert(DbSchema.tableCategories, {
      'name': 'Lavash',
      'color_hex': '#F2C14E',
      'created_at': now,
    });
    final burgerId = await db.insert(DbSchema.tableCategories, {
      'name': 'Burger',
      'color_hex': '#F27A5E',
      'created_at': now,
    });
    final ichimlikId = await db.insert(DbSchema.tableCategories, {
      'name': 'Ichimlik',
      'color_hex': '#4A90E2',
      'created_at': now,
    });
    final desertId = await db.insert(DbSchema.tableCategories, {
      'name': 'Desert',
      'color_hex': '#9B59B6',
      'created_at': now,
    });

    await db.insert(DbSchema.tableProducts, {
      'name': 'Tovuq Lavash',
      'price': 28000,
      'category_id': lavashId,
      'created_at': now,
    });
    await db.insert(DbSchema.tableProducts, {
      'name': "Go'sht Lavash",
      'price': 32000,
      'category_id': lavashId,
      'created_at': now,
    });
    await db.insert(DbSchema.tableProducts, {
      'name': 'Classic Burger',
      'price': 30000,
      'category_id': burgerId,
      'created_at': now,
    });
    await db.insert(DbSchema.tableProducts, {
      'name': 'Double Burger',
      'price': 42000,
      'category_id': burgerId,
      'created_at': now,
    });
    await db.insert(DbSchema.tableProducts, {
      'name': 'Cola 0.5L',
      'price': 12000,
      'category_id': ichimlikId,
      'created_at': now,
    });
    await db.insert(DbSchema.tableProducts, {
      'name': 'Choy',
      'price': 4000,
      'category_id': ichimlikId,
      'created_at': now,
    });
    await db.insert(DbSchema.tableProducts, {
      'name': 'Muzqaymoq',
      'price': 10000,
      'category_id': desertId,
      'created_at': now,
    });
  }
}
