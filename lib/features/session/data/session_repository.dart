import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/db/db_schema.dart';

class SessionRepository {
  SessionRepository(this._db);

  final Database _db;

  Future<Map<String, Object?>?> fetchActiveSession() async {
    final rows = await _db.query(
      DbSchema.tableSessions,
      where: 'ended_at IS NULL',
      orderBy: 'started_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first;
  }

  Future<int> startSession({required int userId}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _db.insert(DbSchema.tableSessions, {
      'started_at': now,
      'started_by_user_id': userId,
    });
  }

  Future<void> endSession({required int sessionId, required int userId}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.update(
      DbSchema.tableSessions,
      {
        'ended_at': now,
        'ended_by_user_id': userId,
      },
      where: 'id = ? AND ended_at IS NULL',
      whereArgs: [sessionId],
    );
  }
}
