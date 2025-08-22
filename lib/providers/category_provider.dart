import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';
import '../services/pocketbase_client.dart';

class CategoryProvider with ChangeNotifier {
  List<Category> _categories = [];
  final CategoryService _categoryService = CategoryService();

  List<Category> get categories => _categories;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<String> get categoryNames => _categories.map((c) => c.name).toList();

  String? _error;
  String? get error => _error;

  Future<void> fetchCategories() async {
    _isLoading = true;
    notifyListeners();
    final pb = await getPocketbaseInstance();

    try {
      final result = await pb.collection('categories').getList();

      _categories = result.items.map<Category>((item) {
        return Category(
          id: item.id,
          name: item.data['name'],
        );
      }).toList();
    } catch (error) {
      print('Error fetching categories: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
