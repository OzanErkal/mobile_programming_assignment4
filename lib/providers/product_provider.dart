import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/product.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  List<Product> _displayedProducts = [];
  bool _isFiltered = false;

  List<Product> get products => _displayedProducts;
  bool get isFiltered => _isFiltered;

  Future<void> loadProducts() async {
    _products = await DatabaseHelper.instance.getAllProducts();
    _displayedProducts = List.from(_products);
    _isFiltered = false;
    notifyListeners();
  }

  Future<Product?> searchByBarcode(String barcode) async {
    final trimmed = barcode.trim();
    if (trimmed.isEmpty) {
      resetSearch();
      return null;
    }

    final found = await DatabaseHelper.instance.getProductByBarcode(trimmed);
    if (found != null) {
      _displayedProducts = [found];
      _isFiltered = true;
      notifyListeners();
    }
    return found;
  }

  void resetSearch() {
    _displayedProducts = List.from(_products);
    _isFiltered = false;
    notifyListeners();
  }

  Future<String?> addProduct(Product product) async {
    final existing =
        await DatabaseHelper.instance.getProductByBarcode(product.barcodeNo);
    if (existing != null) {
      return 'A product with barcode "${product.barcodeNo}" already exists.';
    }
    await DatabaseHelper.instance.insertProduct(product);
    await loadProducts();
    return null; // null means success
  }

  Future<void> updateProduct(Product product) async {
    await DatabaseHelper.instance.updateProduct(product);
    await loadProducts();
  }

  Future<void> deleteProduct(String barcode) async {
    await DatabaseHelper.instance.deleteProduct(barcode);
    await loadProducts();
  }
}