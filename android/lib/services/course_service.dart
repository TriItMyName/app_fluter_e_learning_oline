import '../model/course_model.dart';
import '../repositories/course_repository.dart';

class CourseService {
  late CourseRepository _courseRepository;

  CourseService() {
    _courseRepository = CourseRepository();
  }

  Future<List<Course>> getAllCourses() async {
    return _courseRepository.getAllCourses();
  }

  Future<List<Course>> getCoursesByCategoryId(int categoryId) async {
    return _courseRepository.getCoursesByCategoryId(categoryId);
  }
}
