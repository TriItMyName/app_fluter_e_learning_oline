import 'package:dio/dio.dart';
import '../model/order_detail_model.dart';
import '../utils/api_config.dart';

class OrderDetailRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: Duration(seconds: 5),
    receiveTimeout: Duration(seconds: 3),
  ));

  Future<List<OrderDetail>> getOrderDetailsByOrderId(int orderId) async {
    try {
      final response = await _dio.get('/orderdetails/order/$orderId');
      List<dynamic> data = response.data;
      return data.map((json) => OrderDetail.fromJson(json)).toList();
    } on DioException catch (e) {
      print("Error getting order details: $e");
      throw Exception('Failed to load order details');
    }
  }
}
