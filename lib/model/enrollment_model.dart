class Enrollment {
  final int? id;
  final int? userId;
  final int? courseId;
  final DateTime? enrollmentDate;
  final String? completionStatus;
  final double? sumPrice;
  final int? currentLessonId;

  // Joined fields from Course
  final String? courseName;
  final String? description;
  final String? imageUrl;

  Enrollment({
    this.id,
    this.userId,
    this.courseId,
    this.enrollmentDate,
    this.completionStatus,
    this.sumPrice,
    this.currentLessonId,
    this.courseName,
    this.description,
    this.imageUrl,
  });

  factory Enrollment.fromJson(Map<String, dynamic> json) {
    final idVal = json['EnrollmentID'] ?? json['id'] ?? json['enrollmentId'];
    final int? id = idVal == null ? null : int.tryParse(idVal.toString());

    final userIdVal = json['UserID'] ?? json['userId'];
    final int? userId = userIdVal == null ? null : int.tryParse(userIdVal.toString());

    final courseIdVal = json['CourseID'] ?? json['courseId'];
    final int? courseId = courseIdVal == null ? null : int.tryParse(courseIdVal.toString());

    final rawDate = json['EnrollmentDate'] ?? json['enrollmentDate'];
    DateTime? enrollmentDate;
    if (rawDate != null) {
      try {
        enrollmentDate = DateTime.parse(rawDate.toString());
      } catch (_) {
        enrollmentDate = null;
      }
    }

    final sumPriceVal = json['SumPrice'] ?? json['sumPrice'];
    final double? sumPrice = sumPriceVal == null ? null : double.tryParse(sumPriceVal.toString());
    
    final currentLessonIdVal = json['CurrentLessonID'] ?? json['currentLessonId'];
    final int? currentLessonId = currentLessonIdVal == null ? null : int.tryParse(currentLessonIdVal.toString());

    return Enrollment(
      id: id,
      userId: userId,
      courseId: courseId,
      enrollmentDate: enrollmentDate,
      completionStatus: (json['CompletionStatus'] ?? json['completionStatus'])?.toString(),
      sumPrice: sumPrice,
      currentLessonId: currentLessonId,
      courseName: (json['CourseName'] ?? json['courseName'])?.toString(),
      description: (json['Description'] ?? json['description'])?.toString(),
      imageUrl: (json['Imag'] ?? json['imag'] ?? json['imageUrl'])?.toString(),
    );
  }

  Map<String, dynamic> toJson({bool forBackend = true}) {
    final map = <String, dynamic>{
      if (forBackend && id != null) 'EnrollmentID': id,
      if (userId != null) 'UserID': userId,
      if (courseId != null) 'CourseID': courseId,
      if (enrollmentDate != null) 'EnrollmentDate': enrollmentDate!.toIso8601String(),
      if (completionStatus != null) 'CompletionStatus': completionStatus,
      if (sumPrice != null) 'SumPrice': sumPrice,
      if (currentLessonId != null) 'CurrentLessonID': currentLessonId,
    };
    return map;
  }

  Enrollment copyWith({
    int? id,
    int? userId,
    int? courseId,
    DateTime? enrollmentDate,
    String? completionStatus,
    double? sumPrice,
    int? currentLessonId,
    String? courseName,
    String? description,
    String? imageUrl,
  }) {
    return Enrollment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      courseId: courseId ?? this.courseId,
      enrollmentDate: enrollmentDate ?? this.enrollmentDate,
      completionStatus: completionStatus ?? this.completionStatus,
      sumPrice: sumPrice ?? this.sumPrice,
      currentLessonId: currentLessonId ?? this.currentLessonId,
      courseName: courseName ?? this.courseName,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  String toString() {
    return 'Enrollment(id: $id, userId: $userId, courseId: $courseId, courseName: $courseName, completionStatus: $completionStatus)';
  }
}
