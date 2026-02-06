import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/db/db_schema.dart';
import '../model/telegram_settings.dart';

class TelegramSettingsRepository {
  TelegramSettingsRepository(this._db);

  final Database _db;

  Future<TelegramSettings> fetch() async {
    final rows = await _db.query(
      DbSchema.tableTelegramSettings,
      where: 'id = 1',
      limit: 1,
    );
    if (rows.isEmpty) {
      return TelegramSettings(botToken: '', chatId: '');
    }
    final row = rows.first;
    return TelegramSettings(
      botToken: row['bot_token'] as String,
      chatId: row['chat_id'] as String,
    );
  }

  Future<void> save(TelegramSettings settings) async {
    await _db.insert(
      DbSchema.tableTelegramSettings,
      {
        'id': 1,
        'bot_token': settings.botToken,
        'chat_id': settings.chatId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
