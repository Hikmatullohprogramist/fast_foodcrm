import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/db/db_schema.dart';
import '../../../core/security/pin_hasher.dart';
import '../../auth/model/app_user.dart';
import '../model/user_account.dart';

class UsersRepository {
  UsersRepository(this._db);

  final Database _db;

  Future<List<UserAccount>> fetchUsers() async {
    final rows = await _db.query(
      DbSchema.tableUsers,
      orderBy: 'created_at DESC',
    );
    return rows
        .map(
          (row) => UserAccount(
            id: row['id'] as int,
            name: row['name'] as String,
            role: userRoleFromDb(row['role'] as String),
            isActive: (row['is_active'] as int) == 1,
          ),
        )
        .toList();
  }

  Future<int> createUser({
    required String name,
    required UserRole role,
    required String pin,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _db.insert(DbSchema.tableUsers, {
      'name': name,
      'role': userRoleToDb(role),
      'pin_hash': PinHasher.hash(pin),
      'is_active': 1,
      'created_at': now,
    });
  }

  Future<void> updateUser({
    required int id,
    required String name,
    required UserRole role,
    required bool isActive,
    String? newPin,
  }) async {
    final values = <String, Object?>{
      'name': name,
      'role': userRoleToDb(role),
      'is_active': isActive ? 1 : 0,
    };
    if (newPin != null && newPin.isNotEmpty) {
      values['pin_hash'] = PinHasher.hash(newPin);
    }
    await _db.update(
      DbSchema.tableUsers,
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setActive({
    required int id,
    required bool isActive,
  }) async {
    await _db.update(
      DbSchema.tableUsers,
      {'is_active': isActive ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
