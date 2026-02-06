import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/db/db_schema.dart';
import '../model/report_item.dart';
import '../model/report_summary.dart';
import '../model/session_report_item.dart';

class ReportsRepository {
  ReportsRepository(this._db);

  final Database _db;

  Future<ReportSummary> fetchSummary({
    required int fromMillis,
    required int toMillis,
  }) async {
    final summaryRows = await _db.rawQuery(
      'SELECT '
      'COALESCE(SUM(total_amount), 0) as total_revenue, '
      'COALESCE(COUNT(*), 0) as sales_count '
      'FROM ${DbSchema.tableSales} '
      'WHERE status = ? AND created_at BETWEEN ? AND ?',
      ['completed', fromMillis, toMillis],
    );

    final itemsRows = await _db.rawQuery(
      'SELECT COALESCE(SUM(si.quantity), 0) as total_items '
      'FROM ${DbSchema.tableSaleItems} si '
      'JOIN ${DbSchema.tableSales} s ON s.id = si.sale_id '
      'WHERE s.status = ? AND s.created_at BETWEEN ? AND ?',
      ['completed', fromMillis, toMillis],
    );

    final totalRevenue = (summaryRows.first['total_revenue'] as int?) ?? 0;
    final salesCount = (summaryRows.first['sales_count'] as int?) ?? 0;
    final totalItems = (itemsRows.first['total_items'] as int?) ?? 0;

    return ReportSummary(
      totalRevenue: totalRevenue,
      totalItems: totalItems,
      salesCount: salesCount,
    );
  }

  Future<List<ReportItem>> fetchItems({
    required int fromMillis,
    required int toMillis,
  }) async {
    final rows = await _db.rawQuery(
      'SELECT si.name as name, '
      'SUM(si.quantity) as qty, '
      'MAX(si.price) as unit_price, '
      'SUM(si.total_amount) as total_amount '
      'FROM ${DbSchema.tableSaleItems} si '
      'JOIN ${DbSchema.tableSales} s ON s.id = si.sale_id '
      'WHERE s.status = ? AND s.created_at BETWEEN ? AND ? '
      'GROUP BY si.name '
      'ORDER BY total_amount DESC',
      ['completed', fromMillis, toMillis],
    );

    return rows
        .map(
          (row) => ReportItem(
            name: row['name'] as String,
            quantity: (row['qty'] as int?) ?? 0,
            unitPrice: (row['unit_price'] as int?) ?? 0,
            totalAmount: (row['total_amount'] as int?) ?? 0,
          ),
        )
        .toList();
  }

  Future<List<SessionReportItem>> fetchSessions({
    required int fromMillis,
    required int toMillis,
  }) async {
    final rows = await _db.rawQuery(
      'SELECT id, started_at, ended_at, total_amount '
      'FROM ${DbSchema.tableSessions} '
      'WHERE started_at BETWEEN ? AND ? '
      'ORDER BY started_at DESC',
      [fromMillis, toMillis],
    );

    return rows
        .map(
          (row) => SessionReportItem(
            sessionId: row['id'] as int,
            startedAt: row['started_at'] as int,
            endedAt: row['ended_at'] as int?,
            totalAmount: (row['total_amount'] as int?) ?? 0,
          ),
        )
        .toList();
  }
}
