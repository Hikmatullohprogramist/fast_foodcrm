class TelegramQueueItem {
  TelegramQueueItem({
    required this.id,
    required this.type,
    required this.status,
    required this.attempts,
    required this.createdAt,
    required this.lastError,
    required this.nextTryAt,
  });

  final int id;
  final String type;
  final String status;
  final int attempts;
  final int createdAt;
  final String? lastError;
  final int? nextTryAt;
}
