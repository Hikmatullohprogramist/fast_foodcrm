import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common/utils/utils.dart' as Sqflite;

import '../db/db_schema.dart';
import '../../features/settings/data/telegram_settings_repository.dart';
import 'telegram_queue_item.dart';

class TelegramQueueService {
  TelegramQueueService(this._db, this._settingsRepository);

  final Database _db;
  final TelegramSettingsRepository _settingsRepository;
  Timer? _timer;

  Future<void> start() async {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => processQueue());
    await processQueue();
  }

  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> enqueueMessage({
    required String type,
    required String text,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.insert(DbSchema.tableTelegramQueue, {
      'type': type,
      'payload': jsonEncode({'text': text}),
      'status': 'pending',
      'attempts': 0,
      'created_at': now,
    });
  }

  Future<void> processQueue() async {
    await processQueueOnce();
  }

  Future<TelegramQueueResult> processQueueOnce() async {
    final settings = await _settingsRepository.fetch();
    if (!settings.isConfigured) {
      return const TelegramQueueResult(
        processed: 0,
        sent: 0,
        failed: 0,
        pending: 0,
        lastError: null,
      );
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final rows = await _db.query(
      DbSchema.tableTelegramQueue,
      where: 'status = ? AND (next_try_at IS NULL OR next_try_at <= ?)',
      whereArgs: ['pending', now],
      orderBy: 'created_at ASC',
      limit: 10,
    );

    var sent = 0;
    var failed = 0;
    String? lastError;
    for (final row in rows) {
      final id = row['id'] as int;
      final attempts = (row['attempts'] as int?) ?? 0;
      final payload =
          jsonDecode(row['payload'] as String) as Map<String, dynamic>;
      final text = payload['text'] as String? ?? '';

      final result = await _sendMessage(
        token: settings.botToken,
        chatId: settings.chatId,
        text: text,
      );

      if (result.ok) {
        await _db.update(
          DbSchema.tableTelegramQueue,
          {'status': 'sent', 'last_error': null, 'next_try_at': null},
          where: 'id = ?',
          whereArgs: [id],
        );
        sent += 1;
      } else {
        final nextTry = _nextRetryMillis(attempts + 1);
        await _db.update(
          DbSchema.tableTelegramQueue,
          {
            'attempts': attempts + 1,
            'last_error': result.error,
            'next_try_at': nextTry,
          },
          where: 'id = ?',
          whereArgs: [id],
        );
        failed += 1;
        lastError = result.error;
      }
    }

    final pending =
        Sqflite.firstIntValue(
          await _db.rawQuery(
            'SELECT COUNT(*) FROM ${DbSchema.tableTelegramQueue} WHERE status = ?',
            ['pending'],
          ),
        ) ??
        0;

    return TelegramQueueResult(
      processed: rows.length,
      sent: sent,
      failed: failed,
      pending: pending,
      lastError: lastError,
    );
  }

  Future<TelegramQueueStats> fetchStats() async {
    final pending = Sqflite.firstIntValue(
          await _db.rawQuery(
            'SELECT COUNT(*) FROM ${DbSchema.tableTelegramQueue} WHERE status = ?',
            ['pending'],
          ),
        ) ??
        0;
    final sent = Sqflite.firstIntValue(
          await _db.rawQuery(
            'SELECT COUNT(*) FROM ${DbSchema.tableTelegramQueue} WHERE status = ?',
            ['sent'],
          ),
        ) ??
        0;
    return TelegramQueueStats(pending: pending, sent: sent);
  }

  Future<List<TelegramQueueItem>> fetchItems({int limit = 50}) async {
    final rows = await _db.query(
      DbSchema.tableTelegramQueue,
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows
        .map(
          (row) => TelegramQueueItem(
            id: row['id'] as int,
            type: row['type'] as String,
            status: row['status'] as String,
            attempts: (row['attempts'] as int?) ?? 0,
            createdAt: row['created_at'] as int,
            lastError: row['last_error'] as String?,
            nextTryAt: row['next_try_at'] as int?,
          ),
        )
        .toList();
  }

  Future<void> clearAll() async {
    await _db.delete(DbSchema.tableTelegramQueue);
  }

  Future<void> clearFailed() async {
    await _db.delete(
      DbSchema.tableTelegramQueue,
      where: 'attempts > 0 AND status = ?',
      whereArgs: ['pending'],
    );
  }

  Future<void> retryAll() async {
    await _db.update(
      DbSchema.tableTelegramQueue,
      {'next_try_at': null},
      where: 'status = ?',
      whereArgs: ['pending'],
    );
  }

  Future<_TelegramSendResult> _sendMessage({
    required String token,
    required String chatId,
    required String text,
  }) async {
    try {
      final uri = Uri.parse('https://api.telegram.org/bot$token/sendMessage');
      final response = await http
          .post(uri, body: {'chat_id': chatId, 'text': text})
          .timeout(const Duration(seconds: 8));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const _TelegramSendResult.ok();
      }
      final body = response.body.length > 200
          ? response.body.substring(0, 200)
          : response.body;
      return _TelegramSendResult.fail('http_${response.statusCode}: $body');
    } catch (e) {
      return _TelegramSendResult.fail('exception: $e');
    }
  }

  int _nextRetryMillis(int attempts) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final delaySeconds = (attempts * attempts).clamp(5, 600);
    return now + delaySeconds * 1000;
  }
}

class TelegramQueueResult {
  const TelegramQueueResult({
    required this.processed,
    required this.sent,
    required this.failed,
    required this.pending,
    required this.lastError,
  });

  final int processed;
  final int sent;
  final int failed;
  final int pending;
  final String? lastError;
}

class TelegramQueueStats {
  TelegramQueueStats({required this.pending, required this.sent});

  final int pending;
  final int sent;
}

class _TelegramSendResult {
  const _TelegramSendResult._(this.ok, this.error);

  const _TelegramSendResult.ok() : this._(true, null);

  const _TelegramSendResult.fail(this.error) : ok = false;

  final bool ok;
  final String? error;
}
