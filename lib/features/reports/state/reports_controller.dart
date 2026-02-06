import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/reports_repository.dart';
import '../model/report_item.dart';
import '../model/report_summary.dart';
import '../model/session_report_item.dart';

class ReportsController extends ChangeNotifier {
  ReportsController(this._repository, this._errorMessage)
    : _fromDate = _startOfDay(DateTime.now()),
      _toDate = _endOfDay(DateTime.now());

  final ReportsRepository _repository;
  ReportSummary? _summary;
  List<ReportItem> _items = [];
  List<SessionReportItem> _sessionItems = [];
  bool _isBusy = false;
  String? _errorMessage;
  DateTime _fromDate;
  DateTime _toDate;

  ReportsController.withDefaults(this._repository)
    : _fromDate = _startOfDay(DateTime.now()),
      _toDate = _endOfDay(DateTime.now());

  ReportSummary? get summary => _summary;
  List<ReportItem> get items => _items;
  List<SessionReportItem> get sessionItems => _sessionItems;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;
  DateTime get fromDate => _fromDate;
  DateTime get toDate => _toDate;

  Future<void> load() async {
    _setBusy(true);
    _errorMessage = null;
    try {
      final fromMillis = _fromDate.millisecondsSinceEpoch;
      final toMillis = _toDate.millisecondsSinceEpoch;
      _summary = await _repository.fetchSummary(
        fromMillis: fromMillis,
        toMillis: toMillis,
      );
      _items = await _repository.fetchItems(
        fromMillis: fromMillis,
        toMillis: toMillis,
      );
      _sessionItems = await _repository.fetchSessions(
        fromMillis: fromMillis,
        toMillis: toMillis,
      );
    } catch (_) {
      _errorMessage = 'Hisobot yuklanmadi.';
    }
    _setBusy(false);
  }

  void setRange(DateTime from, DateTime to) {
    _fromDate = _startOfDay(from);
    _toDate = _endOfDay(to);
    notifyListeners();
  }

  Future<String?> exportExcel() async {
    final summary = _summary;
    if (summary == null) return null;

    final excel = Excel.createExcel();
    final sheet = excel['Hisobot'];

    sheet.appendRow(<CellValue?>[
      TextCellValue('From'),
      DateCellValue.fromDateTime(_fromDate),
    ]);
    sheet.appendRow(<CellValue?>[
      TextCellValue('To'),
      DateCellValue.fromDateTime(_toDate),
    ]);
    sheet.appendRow([]);
    sheet.appendRow(<CellValue?>[
      TextCellValue('Jami tushum'),
      IntCellValue(summary.totalRevenue),
    ]);
    sheet.appendRow(<CellValue?>[
      TextCellValue('Sotilgan mahsulotlar'),
      IntCellValue(summary.totalItems),
    ]);
    sheet.appendRow(<CellValue?>[
      TextCellValue('Savdolar soni'),
      IntCellValue(summary.salesCount),
    ]);
    sheet.appendRow([]);
    sheet.appendRow(<CellValue?>[
      TextCellValue('Mahsulot'),
      TextCellValue('Miqdor'),
      TextCellValue('Narx'),
      TextCellValue('Jami'),
    ]);

    for (final item in _items) {
      sheet.appendRow(<CellValue?>[
        TextCellValue(item.name),
        IntCellValue(item.quantity),
        IntCellValue(item.unitPrice),
        IntCellValue(item.totalAmount),
      ]);
    }

    final bytes = excel.encode();
    if (bytes == null) return null;
    final file = await _createExportFile('hisobot', 'xlsx');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<String?> exportPdf() async {
    final summary = _summary;
    if (summary == null) return null;

    final pdf = pw.Document();
    final dateFormat = DateFormat('dd.MM.yyyy');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return [
            pw.Text(
              'Hisobot',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Text('From: ${dateFormat.format(_fromDate)}'),
            pw.Text('To: ${dateFormat.format(_toDate)}'),
            pw.SizedBox(height: 12),
            pw.Text('Jami tushum: ${summary.totalRevenue}'),
            pw.Text('Sotilgan mahsulotlar: ${summary.totalItems}'),
            pw.Text('Savdolar soni: ${summary.salesCount}'),
            pw.SizedBox(height: 12),
            pw.Table.fromTextArray(
              headers: ['Mahsulot', 'Miqdor', 'Narx', 'Jami'],
              data: _items
                  .map(
                    (item) => [
                      item.name,
                      item.quantity.toString(),
                      item.unitPrice.toString(),
                      item.totalAmount.toString(),
                    ],
                  )
                  .toList(),
            ),
          ];
        },
      ),
    );

    final file = await _createExportFile('hisobot', 'pdf');
    await file.writeAsBytes(await pdf.save(), flush: true);
    return file.path;
  }

  Future<File> _createExportFile(String base, String ext) async {
    final dir = await getApplicationDocumentsDirectory();
    final exportDir = Directory('${dir.path}/exports');
    if (!exportDir.existsSync()) {
      exportDir.createSync(recursive: true);
    }
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    return File('${exportDir.path}/$base\_$timestamp.$ext');
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  static DateTime _startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime _endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }
}
