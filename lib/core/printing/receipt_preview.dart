import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../features/pos/model/cart_item.dart';
import '../../features/settings/model/receipt_settings.dart';

Future<void> showReceiptPreview({
  required BuildContext context,
  required List<CartItem> items,
  required int totalAmount,
  required String paymentType,
  required String deliveryType,
  required ReceiptSettings settings,
  String? customerPhone,
  String? customerAddress,
}) async {
  final lines = _buildPreviewLines(
    items: items,
    totalAmount: totalAmount,
    paymentType: paymentType,
    deliveryType: deliveryType,
    settings: settings,
    customerPhone: customerPhone,
    customerAddress: customerAddress,
  );

  await showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Chek preview'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: SelectableText(
              lines.join('\n'),
              style: const TextStyle(
                fontFamily: 'Courier New',
                fontSize: 14,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Yopish'),
          ),
        ],
      );
    },
  );
}

List<String> _buildPreviewLines({
  required List<CartItem> items,
  required int totalAmount,
  required String paymentType,
  required String deliveryType,
  required ReceiptSettings settings,
  String? customerPhone,
  String? customerAddress,
}) {
  final lines = <String>[];
  final now = DateTime.now();
  final dateText = DateFormat('dd.MM.yyyy HH:mm').format(now);

  lines.add(settings.businessName);
  lines.add(settings.phone);
  lines.add(settings.address);
  lines.add(dateText);
  lines.add('------------------------------');
  for (final item in items) {
    final name = item.product.name;
    final qty = item.quantity.toString();
    final price = _formatMoney(item.product.price);
    final total = _formatMoney(item.totalAmount);
    lines.add('$name');
    lines.add('  x$qty   $price   $total');
  }
  lines.add('------------------------------');
  lines.add('Jami: ${_formatMoney(totalAmount)}');
  lines.add("To'lov: ${_paymentLabel(paymentType)}");
  if (deliveryType == 'delivery') {
    lines.add('Delivery');
    if (customerPhone != null && customerPhone.isNotEmpty) {
      lines.add('Tel: $customerPhone');
    }
    if (customerAddress != null && customerAddress.isNotEmpty) {
      lines.add('Manzil: $customerAddress');
    }
  }
  lines.add('');
  lines.add(settings.footer);
  return lines;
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
