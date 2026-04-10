import 'package:dio/dio.dart';
import 'api_config.dart';

// 1. Tạo một Dio instance dùng chung
final dio = Dio(
  BaseOptions(
    baseUrl: ApiConfig.baseUrl, // Lấy url từ cấu hình
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 3),
  ),
);

// 2. (Tùy chọn) Bạn có thể thêm Interceptors để log request hoặc xử lý token tại đây
// Ví dụ:
// dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
