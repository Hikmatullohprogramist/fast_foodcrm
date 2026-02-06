import 'package:flutter/foundation.dart' hide Category;

import '../data/catalog_repository.dart';
import '../model/category.dart';
import '../model/product.dart';

class CatalogController extends ChangeNotifier {
  CatalogController(this._repository);

  final CatalogRepository _repository;
  List<Category> _categories = [];
  List<Product> _products = [];
  bool _isBusy = false;
  String? _errorMessage;
  int? _selectedCategoryId;
  String _search = '';

  List<Category> get categories => _categories;
  List<Product> get products => _products;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;
  int? get selectedCategoryId => _selectedCategoryId;
  String get search => _search;

  Future<void> load() async {
    _setBusy(true);
    _errorMessage = null;
    try {
      _categories = await _repository.fetchCategories();
      await _reloadProducts();
    } catch (e) {
      _errorMessage = 'Katalog yuklanmadi.';
    }
    _setBusy(false);
  }

  Future<void> selectCategory(int? categoryId) async {
    _selectedCategoryId = categoryId;
    await _reloadProducts();
  }

  Future<void> setSearch(String value) async {
    _search = value;
    await _reloadProducts();
  }

  Future<void> _reloadProducts() async {
    _products = await _repository.fetchProducts(
      categoryId: _selectedCategoryId,
      search: _search,
    );
    notifyListeners();
  }

  Future<void> addCategory({
    required String name,
    required String colorHex,
  }) async {
    await _repository.createCategory(name: name, colorHex: colorHex);
    _categories = await _repository.fetchCategories();
    notifyListeners();
  }

  Future<void> updateCategory({
    required int id,
    required String name,
    required String colorHex,
  }) async {
    await _repository.updateCategory(id: id, name: name, colorHex: colorHex);
    _categories = await _repository.fetchCategories();
    notifyListeners();
  }

  Future<void> addProduct({
    required String name,
    required int price,
    required int categoryId,
    required bool isActive,
  }) async {
    await _repository.createProduct(
      name: name,
      price: price,
      categoryId: categoryId,
      isActive: isActive,
    );
    await _reloadProducts();
  }

  Future<void> updateProduct({
    required int id,
    required String name,
    required int price,
    required int categoryId,
    required bool isActive,
  }) async {
    await _repository.updateProduct(
      id: id,
      name: name,
      price: price,
      categoryId: categoryId,
      isActive: isActive,
    );
    await _reloadProducts();
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
