import 'package:dio/dio.dart';
import '../model/lesson_progress_model.dart';
import '../utils/api_config.dart';

class LessonProgressRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: Duration(seconds: 5),
    receiveTimeout: Duration(seconds: 3),
  ));

  Future<List<LessonProgress>> getProgressByEnrollmentId(int enrollmentId) async {
    try {
      final response = await _dio.get('/lesson-progress/enrollment/$enrollmentId');
      List<dynamic> data = response.data;
      return data.map((json) => LessonProgress.fromJson(json)).toList();
    } on DioException catch (e) {
      print("Error getting lesson progress: $e");
      throw Exception('Failed to load lesson progress');
    }
  }

  Future<void> updateProgress(LessonProgress progress) async {
    try {
      await _dio.post(
        '/lesson-progress/update',
        data: progress.toJson(),
      );
    } on DioException catch (e) {
      print("Error updating progress: $e");
      throw Exception('Failed to update progress');
    }
  }
}
