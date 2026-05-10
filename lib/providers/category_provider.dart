import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/database_service.dart';

/// Provider for managing categories.
class CategoryProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  List<CategoryModel> _categories = [];
  bool _isLoading = false;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;

  /// Get category names as string list (for dropdowns).
  List<String> get categoryNames =>
      _categories.map((c) => c.name).toList();

  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await _db.getCategories();
    } catch (e) {
      debugPrint('Error loading categories: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCategory(String name) async {
    if (name.trim().isEmpty) return;
    await _db.insertCategory(name.trim());
    await loadCategories();
  }

  Future<void> deleteCategory(int id) async {
    await _db.deleteCategory(id);
    await loadCategories();
  }
}
