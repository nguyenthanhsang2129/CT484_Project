import 'package:pocketbase/pocketbase.dart';
import '../models/category_model.dart';
import 'pocketbase_client.dart';

class CategoryService {
  Future<List<Category>> fetchCategories() async {
    final pb = await getPocketbaseInstance();
    try {
      final response = await pb.collection('categories').getFullList();
      return response.map((record) {
        return Category(
          id: record.data['id'],
          name: record.data['name'],
        );
      }).toList();
    } catch (error) {
      print('Error fetching categories: $error');
      rethrow;
    }
  }
}
