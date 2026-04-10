import 'package:dio/dio.dart';
import '../model/lesson_model.dart';
import '../utils/api_config.dart';

class LessonRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: Duration(seconds: 5),
    receiveTimeout: Duration(seconds: 3),
  ));

  Future<List<Lesson>> getLessonsByCourseId(int courseId) async {
    try {
      final response = await _dio.get('/lessons/course/$courseId');
      List<dynamic> data = response.data;
      return data.map((json) => Lesson.fromJson(json)).toList();
    } on DioException catch (e) {
      print("Error getting lessons: $e");
      throw Exception('Failed to load lessons for course');
    }
  }
}
