import 'package:flutter/material.dart';
import '../../data/models/product_model.dart';
import '../../data/datasources/local/database_helper.dart';

class ProductProvider extends ChangeNotifier {
  List<ProductModel> _products = [];
  List<String> _categories = [];
  bool _isLoading = false;

  List<ProductModel> get products => _products;
  List<String> get categories => _categories;
  bool get isLoading => _isLoading;

  Future<void> loadProducts() async {
    if (_isLoading) return; // Prevent multiple simultaneous calls
    
    _isLoading = true;
    notifyListeners();
    
    try {
      final db = await DatabaseHelper().database;
      final results = await db.query('products', where: 'active = ?', whereArgs: [1]);
      _products = results.map((m) => ProductModel.fromLocalDb(m)).toList();
      
      // Extract categories from products
      final set = <String>{};
      for (final p in _products) {
        if (p.categoryId != null) {
          set.add(p.categoryId.toString());
        }
      }
      _categories = set.toList()..sort();
    } catch (e) {
      _products = [];
      _categories = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchProducts(String query) async {
    if (query.isEmpty) {
      await loadProducts();
      return;
    }
    
    if (_isLoading) return; // Prevent multiple simultaneous calls
    
    _isLoading = true;
    notifyListeners();
    
    try {
      final db = await DatabaseHelper().database;
      final results = await db.query(
        'products',
        where: 'active = ? AND (name LIKE ? OR barcode LIKE ?)',
        whereArgs: [1, '%$query%', '%$query%'],
      );
      _products = results.map((m) => ProductModel.fromLocalDb(m)).toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  ProductModel? getProductById(int id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
