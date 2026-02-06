class Product {
  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.categoryId,
    required this.isActive,
    required this.createdAt,
    required this.soldCount,
  });

  final int id;
  final String name;
  final int price;
  final int categoryId;
  final bool isActive;
  final int createdAt;
  final int soldCount;
}
