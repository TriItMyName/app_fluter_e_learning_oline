import '../model/order_detail_model.dart';
import '../repositories/order_detail_repository.dart';

class OrderDetailService {
  late OrderDetailRepository _orderDetailRepository;

  OrderDetailService() {
    _orderDetailRepository = OrderDetailRepository();
  }

  Future<List<OrderDetail>> getOrderDetailsByOrderId(int orderId) async {
    return _orderDetailRepository.getOrderDetailsByOrderId(orderId);
  }
}
