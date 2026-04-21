import 'package:dio/dio.dart';
import '../model/category_model.dart';
import '../utils/api_config.dart';

class CategoryRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: Duration(seconds: 5),
    receiveTimeout: Duration(seconds: 3),
  ));

  Future<List<Category>> getAllCategories() async {
    try {
      final response = await _dio.get('/categories');
      List<dynamic> data = response.data;
      return data.map((json) => Category.fromJson(json)).toList();
    } on DioException catch (e) {
      print("Error getting categories: $e");
      throw Exception('Failed to load categories');
    }
  }
}
