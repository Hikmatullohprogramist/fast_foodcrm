import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../auth/model/app_user.dart';
import '../data/session_repository.dart';
import '../../../core/telegram/telegram_queue_service.dart';
import '../../pos/data/sales_repository.dart';

class SessionController extends ChangeNotifier {
  SessionController(
    this._repository,
    this._telegramService,
    this._salesRepository,
  );

  final SessionRepository _repository;
  final TelegramQueueService _telegramService;
  final SalesRepository _salesRepository;
  Map<String, Object?>? _activeSession;
  bool _isBusy = false;
  String? _errorMessage;

  Map<String, Object?>? get activeSession => _activeSession;
  bool get hasActiveSession => _activeSession != null;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Future<void> loadActiveSession() async {
    _activeSession = await _repository.fetchActiveSession();
    notifyListeners();
  }

  Future<bool> startSession(AppUser user) async {
    _setBusy(true);
    _errorMessage = null;
    await _repository.startSession(userId: user.id);
    await loadActiveSession();
    await _telegramService.enqueueMessage(
      type: 'session_start',
      text: 'Ish boshlandi. User: ${user.name}',
    );
    _setBusy(false);
    return true;
  }

  Future<bool> endSession(AppUser user) async {
    final session = _activeSession;
    if (session == null) {
      _errorMessage = 'Aktiv sessiya topilmadi.';
      notifyListeners();
      return false;
    }
    final sessionId = session['id'] as int;
    final totalAmount = await _salesRepository.fetchSessionTotal(
      sessionId: sessionId,
    );
    final startedAt = session['started_at'] as int?;
    _setBusy(true);
    _errorMessage = null;
    await _repository.endSession(
      sessionId: sessionId,
      userId: user.id,
    );
    await loadActiveSession();
    await _sendSessionReport(
      userName: user.name,
      sessionId: sessionId,
      totalAmount: totalAmount,
      startedAt: startedAt,
    );
    _setBusy(false);
    return true;
  }

  Future<void> _sendSessionReport({
    required String userName,
    required int sessionId,
    required int totalAmount,
    required int? startedAt,
  }) async {
    try {
      final items =
          await _salesRepository.fetchSessionReportItems(sessionId: sessionId);
      final format = DateFormat('dd.MM.yyyy HH:mm');
      final startText = startedAt == null
          ? '-'
          : format.format(DateTime.fromMillisecondsSinceEpoch(startedAt));
      final endText = format.format(DateTime.now());
      final buffer = StringBuffer();
      buffer.writeln('Sessiya yakuniy hisobot');
      buffer.writeln('Sessiya: $sessionId');
      buffer.writeln('Boshlanish: $startText');
      buffer.writeln('Tugash: $endText');
      buffer.writeln('User: $userName');
      buffer.writeln('');
      for (final item in items) {
        buffer.writeln(
          '${item.name} | ${item.quantity} | ${item.unitPrice} | ${item.totalAmount}',
        );
      }
      buffer.writeln('');
      final itemsTotal = items.fold<int>(
        0,
        (sum, item) => sum + item.totalAmount,
      );
      final total = totalAmount == 0 ? itemsTotal : totalAmount;
      buffer.writeln('Jami: $total');
      await _telegramService.enqueueMessage(
        type: 'session_report',
        text: buffer.toString(),
      );
    } catch (_) {
      await _telegramService.enqueueMessage(
        type: 'session_report',
        text:
            'Sessiya yakuniy hisobot: $sessionId. Jami: $totalAmount (xatolik bilan qisqa)',
      );
    }
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
