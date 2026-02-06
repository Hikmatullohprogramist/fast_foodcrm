import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/db/db_schema.dart';
import '../model/receipt_settings.dart';

class ReceiptSettingsRepository {
  ReceiptSettingsRepository(this._db);

  final Database _db;

  Future<ReceiptSettings> fetch() async {
    final rows = await _db.query(
      DbSchema.tableReceiptSettings,
      where: 'id = 1',
      limit: 1,
    );
    if (rows.isEmpty) {
      return _defaultSettings();
    }
    final row = rows.first;
    return ReceiptSettings(
      businessName: row['business_name'] as String,
      phone: row['phone'] as String,
      address: row['address'] as String,
      footer: row['footer'] as String,
      logoPath: row['logo_path'] as String?,
      printerName: row['printer_name'] as String,
    );
  }

  Future<void> save(ReceiptSettings settings) async {
    await _db.insert(
      DbSchema.tableReceiptSettings,
      {
        'id': 1,
        'business_name': settings.businessName,
        'phone': settings.phone,
        'address': settings.address,
        'footer': settings.footer,
        'logo_path': settings.logoPath,
        'printer_name': settings.printerName,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  ReceiptSettings _defaultSettings() {
    return ReceiptSettings(
      businessName: 'FAST FOOD POS',
      phone: '+998 00 000 00 00',
      address: 'Toshkent, Manzil 1',
      footer: 'Rahmat!',
      logoPath: null,
      printerName: 'XP-80C',
    );
  }
}
