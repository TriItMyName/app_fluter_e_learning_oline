import '../model/lesson_progress_model.dart';
import '../repositories/lesson_progress_repository.dart';

class LessonProgressService {
  late LessonProgressRepository _lessonProgressRepository;

  LessonProgressService() {
    _lessonProgressRepository = LessonProgressRepository();
  }

  Future<List<LessonProgress>> getProgressByEnrollmentId(int enrollmentId) async {
    return _lessonProgressRepository.getProgressByEnrollmentId(enrollmentId);
  }

  Future<void> updateProgress(LessonProgress progress) async {
    return _lessonProgressRepository.updateProgress(progress);
  }
}
