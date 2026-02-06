class ReceiptSettings {
  ReceiptSettings({
    required this.businessName,
    required this.phone,
    required this.address,
    required this.footer,
    required this.logoPath,
    required this.printerName,
  });

  final String businessName;
  final String phone;
  final String address;
  final String footer;
  final String? logoPath;
  final String printerName;

  ReceiptSettings copyWith({
    String? businessName,
    String? phone,
    String? address,
    String? footer,
    String? logoPath,
    String? printerName,
  }) {
    return ReceiptSettings(
      businessName: businessName ?? this.businessName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      footer: footer ?? this.footer,
      logoPath: logoPath ?? this.logoPath,
      printerName: printerName ?? this.printerName,
    );
  }
}
