import '../model/enrollment_model.dart';
import '../repositories/enrollment_repository.dart';

class EnrollmentService {
  late EnrollmentRepository _enrollmentRepository;

  EnrollmentService() {
    _enrollmentRepository = EnrollmentRepository();
  }

  Future<List<Enrollment>> getEnrollmentsByUserId(int userId) async {
    return _enrollmentRepository.getEnrollmentsByUserId(userId);
  }

  Future<Enrollment?> checkEnrollment(int userId, int courseId) async {
    return _enrollmentRepository.checkEnrollment(userId, courseId);
  }
}
