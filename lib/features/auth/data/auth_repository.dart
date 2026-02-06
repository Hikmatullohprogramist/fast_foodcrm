import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/db/db_schema.dart';
import '../../../core/security/pin_hasher.dart';
import '../model/app_user.dart';

class AuthRepository {
  AuthRepository(this._db);

  final Database _db;

  Future<AppUser?> loginWithPin(String pin) async {
    final hash = PinHasher.hash(pin);
    final rows = await _db.query(
      DbSchema.tableUsers,
      where: 'pin_hash = ? AND is_active = 1',
      whereArgs: [hash],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    final row = rows.first;
    return AppUser(
      id: row['id'] as int,
      name: row['name'] as String,
      role: userRoleFromDb(row['role'] as String),
    );
  }

  Future<bool> verifyAdminPin(String pin) async {
    final hash = PinHasher.hash(pin);
    final rows = await _db.query(
      DbSchema.tableUsers,
      where: 'pin_hash = ? AND role = ? AND is_active = 1',
      whereArgs: [hash, 'admin'],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}
