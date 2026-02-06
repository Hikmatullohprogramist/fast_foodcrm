import 'dart:io';
import 'dart:typed_data';

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:windows_printer/windows_printer.dart';

import '../../features/pos/model/cart_item.dart';
import '../../features/settings/model/receipt_settings.dart';

class ReceiptPrinter {
  ReceiptPrinter({required this.printerName});

  final String printerName;
  final WindowsPrinter _printer = WindowsPrinter();

  Future<void> printReceipt({
    required List<CartItem> items,
    required int totalAmount,
    required String paymentType,
    required String deliveryType,
    required ReceiptSettings settings,
    String? customerPhone,
    String? customerAddress,
  }) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);
    final bytes = <int>[];

    final now = DateTime.now();
    final dateText = DateFormat('dd.MM.yyyy HH:mm').format(now);

    final logo = await _loadLogo(settings.logoPath);
    if (logo != null) {
      bytes.addAll(generator.image(logo, align: PosAlign.center));
    }

    bytes.addAll(
      generator.text(
        _sanitize(settings.businessName),
        styles: const PosStyles(
          align: PosAlign.center,
          bold: true,
          height: PosTextSize.size2,
        ),
      ),
    );
    bytes.addAll(
      generator.text(
        _sanitize(settings.phone),
        styles: const PosStyles(align: PosAlign.center),
      ),
    );
    bytes.addAll(
      generator.text(
        _sanitize(settings.address),
        styles: const PosStyles(align: PosAlign.center),
      ),
    );
    bytes.addAll(
      generator.text(
        _sanitize(dateText),
        styles: const PosStyles(align: PosAlign.center),
      ),
    );
    bytes.addAll(generator.hr());

    for (final item in items) {
      bytes.addAll(
        generator.row([
          PosColumn(text: _sanitize(item.product.name), width: 6),
          PosColumn(
            text: 'x${item.quantity}',
            width: 2,
            styles: const PosStyles(align: PosAlign.right),
          ),
          PosColumn(
            text: _formatMoney(item.product.price),
            width: 2,
            styles: const PosStyles(align: PosAlign.right),
          ),
          PosColumn(
            text: _formatMoney(item.totalAmount),
            width: 2,
            styles: const PosStyles(align: PosAlign.right),
          ),
        ]),
      );
    }

    bytes.addAll(generator.hr());
    bytes.addAll(
      generator.row([
        PosColumn(
          text: _sanitize('Jami'),
          width: 8,
          styles: const PosStyles(bold: true),
        ),
        PosColumn(
          text: _formatMoney(totalAmount),
          width: 4,
          styles: const PosStyles(align: PosAlign.right, bold: true),
        ),
      ]),
    );

    bytes.addAll(
      generator.text(_sanitize('To\'lov: ${_paymentLabel(paymentType)}')),
    );

    if (deliveryType == 'delivery') {
      bytes.addAll(generator.text(_sanitize('Delivery')));
      if (customerPhone != null && customerPhone.isNotEmpty) {
        bytes.addAll(generator.text(_sanitize('Tel: $customerPhone')));
      }
      if (customerAddress != null && customerAddress.isNotEmpty) {
        bytes.addAll(generator.text(_sanitize('Manzil: $customerAddress')));
      }
    }

    bytes.addAll(
      generator.text(
        _sanitize(settings.footer),
        styles: const PosStyles(align: PosAlign.center),
      ),
    );
    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());

    final data = Uint8List.fromList(bytes);
    await WindowsPrinter.printRawData(data: data);
  }

  String _formatMoney(int amount) {
    return NumberFormat.decimalPattern().format(amount);
  }

  String _paymentLabel(String paymentType) {
    switch (paymentType) {
      case 'cash':
        return 'Naqd';
      case 'card':
        return 'Karta';
      case 'mixed':
        return 'Aralash';
      default:
        return paymentType;
    }
  }

  String _sanitize(String value) {
    return value
        .replaceAll('’', "'")
        .replaceAll('‘', "'")
        .replaceAll('“', '"')
        .replaceAll('”', '"')
        .replaceAll('–', '-')
        .replaceAll('—', '-');
  }

  Future<img.Image?> _loadLogo(String? path) async {
    if (path == null || path.isEmpty) return null;
    try {
      if (path.startsWith('asset:')) {
        final data = await rootBundle.load(path.replaceFirst('asset:', ''));
        final bytes = data.buffer.asUint8List();
        return img.decodeImage(bytes);
      }
      final file = File(path);
      if (!file.existsSync()) return null;
      final bytes = await file.readAsBytes();
      return img.decodeImage(bytes);
    } catch (_) {
      return null;
    }
  }
}
