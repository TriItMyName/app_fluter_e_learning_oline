import '../model/lesson_model.dart';
import '../repositories/lesson_repository.dart';

class LessonService {
  late LessonRepository _lessonRepository;

  LessonService() {
    _lessonRepository = LessonRepository();
  }

  Future<List<Lesson>> getLessonsByCourseId(int courseId) async {
    return _lessonRepository.getLessonsByCourseId(courseId);
  }
}
