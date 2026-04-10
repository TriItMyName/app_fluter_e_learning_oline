import 'package:dio/dio.dart';
import '../model/users_model.dart';
import '../utils/dio_client.dart';
import '../utils/purchased_store.dart';

class UserRepository {
  Future<User> getUserById(int id) async {
    try {
      final response = await dio.get('/users/$id');
      return User.fromJson(response.data);
    } on DioException catch (e) {
      print("Error getting user: $e");
      throw Exception('Failed to load user');
    }
  }

  Future<User> login(String email, String password) async {
    try {
      final payload = {'Email': email, 'Password': password};
      final response = await dio.post('/users/checklogin', data: payload);

      if (response.statusCode == 200 && response.data['user'] != null) {
        final user = User.fromJson(response.data['user']);
        // Sau khi đăng nhập thành công, gọi switchUser để tải khóa học đã mua
        await PurchasedStore.I.switchUser(user.id);
        return user;
      } else {
        throw Exception(response.data['message'] ?? 'Login failed');
      }
    } on DioException catch (e) {
      print("Login error: $e");
      throw Exception(e.response?.data?['message'] ?? 'Failed to login');
    }
  }

  Future<User> register(String username, String email, String password) async {
    try {
      final payload = {'username': username, 'email': email, 'password': password};
      final response = await dio.post('/users', data: payload);

      if (response.statusCode == 201 && response.data['user'] != null) {
        final user = User.fromJson(response.data['user']);
        // Sau khi đăng ký thành công, cũng gọi switchUser
        await PurchasedStore.I.switchUser(user.id);
        return user;
      } else {
        throw Exception(response.data['message'] ?? 'Registration failed');
      }
    } on DioException catch (e) {
      print("Registration error: $e");
      throw Exception(e.response?.data?['message'] ?? 'Failed to register');
    }
  }
}
