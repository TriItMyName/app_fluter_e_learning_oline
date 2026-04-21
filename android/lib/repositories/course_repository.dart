import 'package:dio/dio.dart';
import '../model/course_model.dart';
import '../utils/api_config.dart';

class CourseRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: Duration(seconds: 5),
    receiveTimeout: Duration(seconds: 3),
  ));

  Future<List<Course>> getAllCourses() async {
    try {
      final response = await _dio.get('/courses');
      List<dynamic> data = response.data;
      return data.map((json) => Course.fromJson(json)).toList();
    } on DioException catch (e) {
      print("Error getting courses: $e");
      throw Exception('Failed to load courses');
    }
  }

  Future<List<Course>> getCoursesByCategoryId(int categoryId) async {
    try {
      final response = await _dio.get('/courses/category/$categoryId');
      List<dynamic> data = response.data;
      return data.map((json) => Course.fromJson(json)).toList();
    } on DioException catch (e) {
      print("Error getting courses by category: $e");
      throw Exception('Failed to load courses for category');
    }
  }

  Future<Course> getCourseById(int courseId) async {
    try {
      final response = await _dio.get('/courses/$courseId');
      return Course.fromJson(response.data);
    } on DioException catch (e) {
      print("Error getting course by ID: $e");
      throw Exception('Failed to load course details');
    }
  }

  Future<List<Map<String, dynamic>>> getEnrolledCourses(int userId) async {
    try {
      final response = await _dio.get('/enrollments/user/$userId');
      List<dynamic> data = response.data;
      return data.map((json) => json as Map<String, dynamic>).toList();
    } on DioException catch (e) {
      print("Error getting enrolled courses: $e");
      throw Exception('Failed to load enrolled courses');
    }
  }
}
