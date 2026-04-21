// Flutter Models Example
// lib/models/course.dart
class Course {
  final int courseID;
  final String courseName;
  final String description;
  final int categoryID;
  final double price;
  final String createdAt;
  final String imag;

  Course({
    required this.courseID,
    required this.courseName,
    required this.description,
    required this.categoryID,
    required this.price,
    required this.createdAt,
    required this.imag,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      courseID: json['CourseID'] ?? 0,
      courseName: json['CourseName'] ?? '',
      description: json['Description'] ?? '',
      categoryID: json['CategoryID'] ?? 0,
      price: (json['Price'] ?? 0.0).toDouble(),
      createdAt: json['CreatedAt'] ?? '',
      imag: json['Imag'] ?? '', // URL đã được backend xử lý: "http://IP:3000/products/IELTS.png"
    );
  }
}

// lib/models/lesson.dart
class Lesson {
  final int lessonID;
  final int courseID;
  final String lessonTitle;
  final String videoURL;
  final int duration;
  final int orderIndex;
  final String createdAt;

  Lesson({
    required this.lessonID,
    required this.courseID,
    required this.lessonTitle,
    required this.videoURL,
    required this.duration,
    required this.orderIndex,
    required this.createdAt,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      lessonID: json['LessonID'] ?? 0,
      courseID: json['CourseID'] ?? 0,
      lessonTitle: json['LessonTitle'] ?? '',
      videoURL: json['VideoURL'] ?? '', // URL đã được backend xử lý: "http://IP:3000/videos/video.mp4"
      duration: json['Duration'] ?? 0,
      orderIndex: json['OrderIndex'] ?? 0,
      createdAt: json['CreatedAt'] ?? '',
    );
  }
}

// lib/models/enrollment.dart
class Enrollment {
  final int enrollmentID;
  final int userID;
  final int courseID;
  final String enrollmentDate;
  final String? completionStatus;
  final double? sumPrice;
  final int? currentLessonID;

  Enrollment({
    required this.enrollmentID,
    required this.userID,
    required this.courseID,
    required this.enrollmentDate,
    this.completionStatus,
    this.sumPrice,
    this.currentLessonID,
  });

  factory Enrollment.fromJson(Map<String, dynamic> json) {
    return Enrollment(
      enrollmentID: json['EnrollmentID'] ?? 0,
      userID: json['UserID'] ?? 0,
      courseID: json['CourseID'] ?? 0,
      enrollmentDate: json['EnrollmentDate'] ?? '',
      completionStatus: json['CompletionStatus'],
      sumPrice: (json['SumPrice'] ?? 0.0).toDouble(),
      currentLessonID: json['CurrentLessonID'],
    );
  }
}

// lib/models/lesson_progress.dart
class LessonProgress {
  final int progressID;
  final int enrollmentID;
  final int lessonID;
  final double watchedPercentage;
  final bool isCompleted;
  final String lastWatchedAt;

  LessonProgress({
    required this.progressID,
    required this.enrollmentID,
    required this.lessonID,
    required this.watchedPercentage,
    required this.isCompleted,
    required this.lastWatchedAt,
  });

  factory LessonProgress.fromJson(Map<String, dynamic> json) {
    return LessonProgress(
      progressID: json['ProgressID'] ?? 0,
      enrollmentID: json['EnrollmentID'] ?? 0,
      lessonID: json['LessonID'] ?? 0,
      watchedPercentage: (json['WatchedPercentage'] ?? 0.0).toDouble(),
      isCompleted: json['IsCompleted'] ?? false,
      lastWatchedAt: json['LastWatchedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'EnrollmentID': enrollmentID,
      'LessonID': lessonID,
      'WatchedPercentage': watchedPercentage,
      'IsCompleted': isCompleted,
    };
  }
}

// Complete API Service cho Flutter
// lib/services/complete_api_service.dart
class CompleteApiService {
  static final _repository = AppRepository();

  // Courses
  static Future<List<Course>> getAllCourses() async {
    return await _repository.getCourses();
  }

  static Future<Course?> getCourseById(int courseId) async {
    try {
      final response = await ApiService.dio.get('/courses/$courseId');
      if (response.statusCode == 200) {
        return Course.fromJson(response.data);
      }
    } catch (e) {
      print('Error getting course: $e');
    }
    return null;
  }

  static Future<List<Course>> getCoursesByCategory(int categoryId) async {
    try {
      final response = await ApiService.dio.get('/courses/category/$categoryId');
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((json) => Course.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('Error getting courses by category: $e');
    }
    return [];
  }

  // Lessons
  static Future<List<Lesson>> getLessonsByCourse(int courseId) async {
    return await _repository.getLessons(courseId);
  }

  static Future<Lesson?> getLessonById(int lessonId) async {
    try {
      final response = await ApiService.dio.get('/lessons/$lessonId');
      if (response.statusCode == 200) {
        return Lesson.fromJson(response.data);
      }
    } catch (e) {
      print('Error getting lesson: $e');
    }
    return null;
  }

  static Future<Lesson?> getFirstLesson(int courseId) async {
    try {
      final response = await ApiService.dio.get('/lessons/course/$courseId/first');
      if (response.statusCode == 200) {
        return Lesson.fromJson(response.data);
      }
    } catch (e) {
      print('Error getting first lesson: $e');
    }
    return null;
  }

  // Enrollments
  static Future<List<Enrollment>> getEnrollmentsByUser(int userId) async {
    try {
      final response = await ApiService.dio.get('/enrollments/user/$userId');
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((json) => Enrollment.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('Error getting enrollments: $e');
    }
    return [];
  }

  static Future<bool> isUserEnrolled(int userId, int courseId) async {
    try {
      final response = await ApiService.dio.get('/enrollments/check/$userId/$courseId');
      if (response.statusCode == 200) {
        return response.data['isEnrolled'] ?? false;
      }
    } catch (e) {
      print('Error checking enrollment: $e');
    }
    return false;
  }

  static Future<Enrollment?> createEnrollment(Enrollment enrollment) async {
    try {
      final response = await ApiService.dio.post('/enrollments', data: {
        'UserID': enrollment.userID,
        'CourseID': enrollment.courseID,
        'CompletionStatus': enrollment.completionStatus,
        'SumPrice': enrollment.sumPrice,
        'CurrentLessonID': enrollment.currentLessonID,
      });
      if (response.statusCode == 201) {
        return Enrollment.fromJson(response.data);
      }
    } catch (e) {
      print('Error creating enrollment: $e');
    }
    return null;
  }

  // Lesson Progress
  static Future<List<LessonProgress>> getProgressByEnrollment(int enrollmentId) async {
    try {
      final response = await ApiService.dio.get('/lesson-progress/enrollment/$enrollmentId');
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((json) => LessonProgress.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('Error getting progress: $e');
    }
    return [];
  }

  static Future<bool> updateProgress(LessonProgress progress) async {
    try {
      final response = await ApiService.dio.post('/lesson-progress/update', 
          data: progress.toJson());
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating progress: $e');
      return false;
    }
  }

  static Future<bool> markLessonCompleted(int enrollmentId, int lessonId) async {
    try {
      final response = await ApiService.dio.put(
          '/lesson-progress/enrollment/$enrollmentId/lesson/$lessonId/complete');
      return response.statusCode == 200;
    } catch (e) {
      print('Error marking lesson completed: $e');
      return false;
    }
  }

  // Categories
  static Future<List<dynamic>> getCategories() async {
    try {
      final response = await ApiService.dio.get('/categories');
      if (response.statusCode == 200) {
        return response.data as List;
      }
    } catch (e) {
      print('Error getting categories: $e');
    }
    return [];
  }
}

/* 
USAGE EXAMPLES:

// Load courses trong Flutter
Future<void> loadCourses() async {
  final courses = await CompleteApiService.getAllCourses();
  
  // courses[0].imag = "http://192.168.1.100:3000/products/IELTS.png" (auto IP)
  setState(() {
    _courses = courses;
  });
}

// Load lessons và play video
Future<void> playVideo(int courseId) async {
  final lessons = await CompleteApiService.getLessonsByCourse(courseId);
  
  // lessons[0].videoURL = "http://192.168.1.100:3000/videos/IELTS_Reading_B1.mp4" (auto IP)
  _videoController = VideoPlayerController.network(lessons[0].videoURL);
  await _videoController.initialize();
  _videoController.play();
}

// Update progress khi user xem video
Future<void> updateWatchProgress(int enrollmentId, int lessonId, double percentage) async {
  final progress = LessonProgress(
    progressID: 0,
    enrollmentID: enrollmentId,
    lessonID: lessonId,
    watchedPercentage: percentage,
    isCompleted: percentage >= 90.0,
    lastWatchedAt: DateTime.now().toIso8601String(),
  );
  
  await CompleteApiService.updateProgress(progress);
}
*/