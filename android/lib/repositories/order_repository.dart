import 'package:dio/dio.dart';
import '../model/order_model.dart';
import '../utils/api_config.dart';

class OrderRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: Duration(seconds: 5),
    receiveTimeout: Duration(seconds: 3),
  ));

  Future<List<Order>> getProcessedOrdersByUserId(int userId) async {
    try {
      final response = await _dio.get('/orders/processed/$userId');
      List<dynamic> data = response.data;
      return data.map((json) => Order.fromJson(json)).toList();
    } on DioException catch (e) {
      print("Error getting processed orders: $e");
      throw Exception('Failed to load processed orders');
    }
  }
}
