class SessionReportItem {
  SessionReportItem({
    required this.sessionId,
    required this.startedAt,
    required this.endedAt,
    required this.totalAmount,
  });

  final int sessionId;
  final int startedAt;
  final int? endedAt;
  final int totalAmount;
}
