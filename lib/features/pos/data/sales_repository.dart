import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/db/db_schema.dart';
import '../model/cart_item.dart';
import '../model/sale_record.dart';
import '../../reports/model/report_item.dart';

class SalesRepository {
  SalesRepository(this._db);

  final Database _db;

  Future<int> createSale({
    required int sessionId,
    required String paymentType,
    required List<CartItem> items,
    required String deliveryType,
    String? customerPhone,
    String? customerAddress,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final totalAmount = items.fold<int>(
      0,
      (sum, item) => sum + item.totalAmount,
    );

    return _db.transaction((txn) async {
      final saleId = await txn.insert(DbSchema.tableSales, {
        'session_id': sessionId,
        'created_at': now,
        'total_amount': totalAmount,
        'payment_type': paymentType,
        'delivery_type': deliveryType,
        'customer_phone': customerPhone,
        'customer_address': customerAddress,
        'status': 'completed',
      });

      for (final item in items) {
        await txn.insert(DbSchema.tableSaleItems, {
          'sale_id': saleId,
          'product_id': item.product.id,
          'name': item.product.name,
          'price': item.product.price,
          'quantity': item.quantity,
          'total_amount': item.totalAmount,
        });
        await txn.rawUpdate(
          'UPDATE ${DbSchema.tableProducts} '
          'SET sold_count = sold_count + ? '
          'WHERE id = ?',
          [item.quantity, item.product.id],
        );
      }

      await txn.rawUpdate(
        'UPDATE ${DbSchema.tableSessions} '
        'SET total_amount = total_amount + ? '
        'WHERE id = ?',
        [totalAmount, sessionId],
      );

      return saleId;
    });
  }

  Future<List<SaleRecord>> fetchRecentSales({
    required int sessionId,
    int limit = 20,
  }) async {
    final rows = await _db.query(
      DbSchema.tableSales,
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows
        .map(
          (row) => SaleRecord(
            id: row['id'] as int,
            createdAt: row['created_at'] as int,
            totalAmount: row['total_amount'] as int,
            paymentType: row['payment_type'] as String,
            status: row['status'] as String,
          ),
        )
        .toList();
  }

  Future<List<ReportItem>> fetchSessionReportItems({
    required int sessionId,
  }) async {
    final rows = await _db.rawQuery(
      'SELECT si.name as name, '
      'SUM(si.quantity) as qty, '
      'MAX(si.price) as unit_price, '
      'SUM(si.total_amount) as total_amount '
      'FROM ${DbSchema.tableSaleItems} si '
      'JOIN ${DbSchema.tableSales} s ON s.id = si.sale_id '
      'WHERE s.session_id = ? AND s.status = ? '
      'GROUP BY si.name '
      'ORDER BY total_amount DESC',
      [sessionId, 'completed'],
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

  Future<int> fetchSessionTotal({
    required int sessionId,
  }) async {
    final rows = await _db.rawQuery(
      'SELECT COALESCE(SUM(total_amount), 0) as total_amount '
      'FROM ${DbSchema.tableSales} '
      'WHERE session_id = ? AND status = ?',
      [sessionId, 'completed'],
    );
    return (rows.first['total_amount'] as int?) ?? 0;
  }

  Future<void> cancelLastSale({
    required int sessionId,
  }) async {
    final rows = await _db.query(
      DbSchema.tableSales,
      where: 'session_id = ? AND status = ?',
      whereArgs: [sessionId, 'completed'],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return;
    final saleId = rows.first['id'] as int;
    await _rollbackSale(saleId: saleId, status: 'cancelled');
  }

  Future<void> refundSale({
    required int saleId,
    required int userId,
  }) async {
    await _rollbackSale(
      saleId: saleId,
      status: 'refunded',
      refundedByUserId: userId,
    );
  }

  Future<void> _rollbackSale({
    required int saleId,
    required String status,
    int? refundedByUserId,
  }) async {
    final saleRows = await _db.query(
      DbSchema.tableSales,
      where: 'id = ?',
      whereArgs: [saleId],
      limit: 1,
    );
    if (saleRows.isEmpty) return;
    final sale = saleRows.first;
    if (sale['status'] != 'completed') return;
    final sessionId = sale['session_id'] as int;
    final totalAmount = sale['total_amount'] as int;
    final now = DateTime.now().millisecondsSinceEpoch;

    await _db.transaction((txn) async {
      final items = await txn.query(
        DbSchema.tableSaleItems,
        where: 'sale_id = ?',
        whereArgs: [saleId],
      );
      for (final item in items) {
        final productId = item['product_id'] as int;
        final qty = item['quantity'] as int;
        await txn.rawUpdate(
          'UPDATE ${DbSchema.tableProducts} '
          'SET sold_count = MAX(sold_count - ?, 0) '
          'WHERE id = ?',
          [qty, productId],
        );
      }
      await txn.rawUpdate(
        'UPDATE ${DbSchema.tableSessions} '
        'SET total_amount = total_amount - ? '
        'WHERE id = ?',
        [totalAmount, sessionId],
      );
      await txn.update(
        DbSchema.tableSales,
        {
          'status': status,
          if (status == 'refunded') 'refunded_at': now,
          if (status == 'cancelled') 'cancelled_at': now,
          if (refundedByUserId != null) 'refunded_by_user_id': refundedByUserId,
        },
        where: 'id = ?',
        whereArgs: [saleId],
      );
    });
  }
}
