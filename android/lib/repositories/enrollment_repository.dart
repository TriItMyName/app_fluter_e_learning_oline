import 'package:dio/dio.dart';
import '../model/enrollment_model.dart';
import '../utils/api_config.dart';

class EnrollmentRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: Duration(seconds: 5),
    receiveTimeout: Duration(seconds: 3),
  ));

  Future<List<Enrollment>> getEnrollmentsByUserId(int userId) async {
    try {
      final response = await _dio.get('/enrollments/user/$userId');
      List<dynamic> data = response.data;
      return data.map((json) => Enrollment.fromJson(json)).toList();
    } on DioException catch (e) {
      print("Error getting enrollments: $e");
      throw Exception('Failed to load enrollments');
    }
  }

  Future<Enrollment?> checkEnrollment(int userId, int courseId) async {
    try {
      final response = await _dio.get('/enrollments/check/$userId/$courseId');
      if (response.data != null && response.data.toString().isNotEmpty) {
        return Enrollment.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      print("Error checking enrollment: $e");
      throw Exception('Failed to check enrollment');
    }
  }
}
