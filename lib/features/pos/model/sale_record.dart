class SaleRecord {
  SaleRecord({
    required this.id,
    required this.createdAt,
    required this.totalAmount,
    required this.paymentType,
    required this.status,
  });

  final int id;
  final int createdAt;
  final int totalAmount;
  final String paymentType;
  final String status;
}
