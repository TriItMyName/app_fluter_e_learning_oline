import 'package:flutter/foundation.dart';
import '../repositories/course_repository.dart';

class PurchasedStore {
  PurchasedStore._();
  static final PurchasedStore I = PurchasedStore._();

  final CourseRepository _repo = CourseRepository();
  int? _currentUserId;

  final ValueNotifier<Set<int>> purchased = ValueNotifier<Set<int>>({});

  @Deprecated('Sẽ được thay thế bằng switchUser')
  Future<void> load() async {}

  Future<void> switchUser(int? userId) async {
    _currentUserId = userId;
    if (userId == null) {
      purchased.value = {};
      return;
    }
    await _loadFromApi(userId);
  }

  Future<void> _loadFromApi(int userId) async {
    try {
      final enrolledCourses = await _repo.getEnrolledCourses(userId);
      final ids = enrolledCourses.map<int>((course) => course['course_id'] as int).toSet();
      purchased.value = ids;
    } catch (e) {
      print('Lỗi khi tải danh sách khóa học đã mua: $e');
      purchased.value = {};
    }
  }

  void addPurchasedCourse(int courseId) {
    if (_currentUserId == null) return;
    final currentIds = purchased.value;
    if (!currentIds.contains(courseId)) {
      purchased.value = Set<int>.from(currentIds)..add(courseId);
    }
  }

  void addPurchasedCourses(List<int> courseIds) {
    if (_currentUserId == null || courseIds.isEmpty) return;
    final currentIds = purchased.value;
    final newIds = courseIds.where((id) => !currentIds.contains(id));
    if (newIds.isEmpty) return;
    purchased.value = Set<int>.from(currentIds)..addAll(newIds);
  }

  bool isPurchased(int courseId) {
    return purchased.value.contains(courseId);
  }
}
