import '../model/order_model.dart';
import '../repositories/order_repository.dart';

class OrderService {
  late OrderRepository _orderRepository;

  OrderService() {
    _orderRepository = OrderRepository();
  }

  Future<List<Order>> getProcessedOrdersByUserId(int userId) async {
    return _orderRepository.getProcessedOrdersByUserId(userId);
  }
}
