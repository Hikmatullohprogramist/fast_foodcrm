import 'package:flutter/foundation.dart';

import '../model/cart_item.dart';
import '../model/product.dart';

class CartController extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalAmount =>
      _items.fold(0, (sum, item) => sum + item.totalAmount);

  void add(Product product) {
    final existing = _items.where((item) => item.product.id == product.id);
    if (existing.isNotEmpty) {
      existing.first.quantity += 1;
    } else {
      _items.add(CartItem(product: product, quantity: 1));
    }
    notifyListeners();
  }

  void increment(CartItem item) {
    item.quantity += 1;
    notifyListeners();
  }

  void decrement(CartItem item) {
    item.quantity -= 1;
    if (item.quantity <= 0) {
      _items.removeWhere((entry) => entry.product.id == item.product.id);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  bool get isEmpty => _items.isEmpty;
}
