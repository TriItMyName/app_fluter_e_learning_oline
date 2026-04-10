import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  // Tạo một singleton để đảm bảo chỉ có một instance của service này
  ConnectivityService._privateConstructor();
  static final ConnectivityService instance = ConnectivityService._privateConstructor();

  final Connectivity _connectivity = Connectivity();

  // StreamController để phát đi trạng thái kết nối mới
  final StreamController<ConnectivityResult> _connectionStatusController = StreamController<ConnectivityResult>.broadcast();

  // Cung cấp một Stream cho các widget khác có thể lắng nghe
  Stream<ConnectivityResult> get connectionStatusStream => _connectionStatusController.stream;

  /// Khởi tạo service này. 
  /// Nên được gọi ở hàm main() của ứng dụng.
  void initialize() {
    _connectivity.onConnectivityChanged.listen((ConnectivityResult result) {
      _connectionStatusController.add(result);
    });
  }

  /// Một hàm đơn giản để kiểm tra ngay lập tức xem có kết nối mạng hay không.
  Future<bool> isConnected() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  /// Đừng quên gọi hàm này khi không cần dùng đến service nữa
  /// (thường là không cần trong hầu hết các ứng dụng)
  void dispose() {
    _connectionStatusController.close();
  }
}
