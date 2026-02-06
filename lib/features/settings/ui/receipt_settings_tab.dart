import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/touch_input_field.dart';
import '../../../core/ui/touch_keyboard.dart';
import '../model/receipt_settings.dart';
import '../state/receipt_settings_controller.dart';

class ReceiptSettingsTab extends StatefulWidget {
  const ReceiptSettingsTab({super.key});

  @override
  State<ReceiptSettingsTab> createState() => _ReceiptSettingsTabState();
}

class _ReceiptSettingsTabState extends State<ReceiptSettingsTab> {
  final _businessController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _footerController = TextEditingController();
  final _printerController = TextEditingController();
  final _logoController = TextEditingController();
  ReceiptSettings? _lastSettings;

  @override
  void dispose() {
    _businessController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _footerController.dispose();
    _printerController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsController = context.watch<ReceiptSettingsController>();
    final settings = settingsController.settings;

    if (settings == null && !settingsController.isBusy) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<ReceiptSettingsController>().load();
      });
    }

    if (settingsController.isBusy && settings == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (settings != null && settings != _lastSettings) {
      _businessController.text = settings.businessName;
      _phoneController.text = settings.phone;
      _addressController.text = settings.address;
      _footerController.text = settings.footer;
      _printerController.text = settings.printerName;
      _logoController.text = settings.logoPath ?? '';
      _lastSettings = settings;
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chek sozlamalari',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 320,
                child: TouchInputField(
                  controller: _businessController,
                  keyboardType: TouchKeyboardType.alpha,
                  labelText: 'Korxona nomi',
                ),
              ),
              SizedBox(
                width: 240,
                child: TouchInputField(
                  controller: _phoneController,
                  keyboardType: TouchKeyboardType.numeric,
                  labelText: 'Telefon',
                ),
              ),
              SizedBox(
                width: 360,
                child: TouchInputField(
                  controller: _addressController,
                  keyboardType: TouchKeyboardType.alpha,
                  labelText: 'Manzil',
                ),
              ),
              SizedBox(
                width: 320,
                child: TouchInputField(
                  controller: _footerController,
                  keyboardType: TouchKeyboardType.alpha,
                  labelText: 'Footer',
                ),
              ),
              SizedBox(
                width: 260,
                child: TouchInputField(
                  controller: _printerController,
                  keyboardType: TouchKeyboardType.alphanumeric,
                  labelText: 'Printer nomi',
                ),
              ),
              SizedBox(
                width: 360,
                child: TouchInputField(
                  controller: _logoController,
                  keyboardType: TouchKeyboardType.alphanumeric,
                  labelText: 'Logo path (ixtiyoriy)',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (settingsController.errorMessage != null)
            Text(
              settingsController.errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: settingsController.isBusy
                ? null
                : () async {
                    final newSettings = ReceiptSettings(
                      businessName: _businessController.text.trim(),
                      phone: _phoneController.text.trim(),
                      address: _addressController.text.trim(),
                      footer: _footerController.text.trim(),
                      logoPath: _logoController.text.trim().isEmpty
                          ? null
                          : _logoController.text.trim(),
                      printerName: _printerController.text.trim().isEmpty
                          ? 'XP-80C'
                          : _printerController.text.trim(),
                    );
                    await settingsController.save(newSettings);
                  },
            child: Text(settingsController.isBusy ? 'Saqlanmoqda...' : 'Saqlash'),
          ),
        ],
      ),
    );
  }
}
