import '../model/users_model.dart';
import '../repositories/user_repository.dart';

class UserService {
  // Khai báo repository
  late UserRepository _userRepository;

  // Hàm khởi tạo
  UserService() {
    _userRepository = UserRepository();
  }

  // Các hàm của service chỉ đơn giản là gọi đến repository tương ứng

  Future<User> login(String email, String password) async {
    return _userRepository.login(email, password);
  }

  Future<User> register(String username, String email, String password) async {
    return _userRepository.register(username, email, password);
  }

  Future<User> getUserById(int id) async {
    return _userRepository.getUserById(id);
  }
}
