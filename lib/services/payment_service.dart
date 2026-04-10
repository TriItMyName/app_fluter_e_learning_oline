import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:app_fluter_e_learning_oline/utils/api_config.dart';

class CreatedPayment {
  final Uri url;
  final String orderId;
  final String requestId;

  CreatedPayment({
    required this.url,
    required this.orderId,
    required this.requestId,
  });
}

class PaymentService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
  ));

  Future<CreatedPayment> createMoMoPayment({
    required num amount,
    required String orderInfo,
    Map<String, dynamic>? extra,
  }) async {
    final base = ApiConfig.baseUrl; // ví dụ: http://10.0.2.2:3000/api
    final resp = await _dio.post(
      '$base/momo/create',
      data: {
        'amount': amount,
        'orderInfo': orderInfo,
        'extraData':
        extra == null ? '' : base64Encode(utf8.encode(json.encode(extra))),
      },
    );

    final data = resp.data is Map ? resp.data['data'] : null;
    if (data == null) {
      throw Exception('Không nhận được phản hồi hợp lệ từ /momo/create');
    }

    final payUrl = (data['deeplink'] ?? data['payUrl'] ?? data['payUrlWeb'] ?? data['qrCodeUrl'])?.toString();
    if (payUrl == null || payUrl.isEmpty) {
      throw Exception('Không tìm thấy đường dẫn thanh toán trong phản hồi MoMo');
    }

    return CreatedPayment(
      url: Uri.parse(payUrl),
      orderId: data['orderId']?.toString() ?? '',
      requestId: data['requestId']?.toString() ?? '',
    );
  }

  Future<Map<String, dynamic>> verifyMoMoPayment({
    required String orderId,
    required String requestId,
  }) async {
    final base = ApiConfig.baseUrl; // ví dụ: http://10.0.2.2:3000/api
    final resp = await _dio.get(
      '$base/momo/query',
      queryParameters: {'orderId': orderId, 'requestId': requestId},
    );
    if (resp.data is Map<String, dynamic>) return resp.data;
    return {'data': resp.data};
  }
}
