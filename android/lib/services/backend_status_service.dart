import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../utils/api_config.dart';

// Lớp này kế thừa ChangeNotifier để có thể được sử dụng với Provider
class BackendStatusService extends ChangeNotifier {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: Duration(seconds: 3), // Thời gian chờ ngắn để ping
  ));

  // Trạng thái kết nối tới backend
  bool _isBackendReachable = false;
  bool get isBackendReachable => _isBackendReachable;

  // Timer để thực hiện ping định kỳ
  Timer? _timer;

  BackendStatusService() {
    // Bắt đầu ping ngay khi service được tạo
    startPolling();
  }

  /// Bắt đầu quá trình kiểm tra kết nối định kỳ (mỗi 10 giây)
  void startPolling() {
    // Hủy timer cũ nếu có để tránh chạy nhiều lần
    _timer?.cancel();
    // Gọi ngay lần đầu tiên để có trạng thái tức thì
    pingBackend(); 
    // Sau đó lặp lại mỗi 10 giây
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      pingBackend();
    });
  }

  /// Gửi một request "ping" tới backend để kiểm tra
  Future<void> pingBackend() async {
    try {
      // Sử dụng endpoint /ping mà bạn đã có trong server.js
      final response = await _dio.get('/ping');
      
      // Nếu nhận được phản hồi thành công
      if (response.statusCode == 200) {
        // Chỉ cập nhật và thông báo nếu trạng thái thay đổi
        if (!_isBackendReachable) {
          _isBackendReachable = true;
          notifyListeners(); // "Phát thanh" cho UI biết
          print('Backend is reachable.');
        }
      } else {
        // Nếu có phản hồi nhưng không phải 200 OK
        if (_isBackendReachable) {
          _isBackendReachable = false;
          notifyListeners();
          print('Backend unreachable (Status: ${response.statusCode}).');
        }
      }
    } catch (e) {
      // Nếu có lỗi (timeout, không tìm thấy host, ...)
      if (_isBackendReachable) {
        _isBackendReachable = false;
        notifyListeners();
        print('Backend unreachable (Error: $e).');
      }
    }
  }

  /// Dọn dẹp timer khi không cần dùng đến service nữa
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
