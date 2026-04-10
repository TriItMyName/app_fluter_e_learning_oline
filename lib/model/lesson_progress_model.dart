class LessonProgress {
  final int? progressId;
  final int? enrollmentId;
  final int? lessonId;
  final double? watchedPercentage;
  final bool isCompleted;
  final DateTime? lastWatchedAt;

  // Fields from joined Lesson table
  final String? lessonTitle;
  final String? duration;
  final int? orderIndex;

  LessonProgress({
    this.progressId,
    this.enrollmentId,
    this.lessonId,
    this.watchedPercentage,
    this.isCompleted = false,
    this.lastWatchedAt,
    // Joined fields
    this.lessonTitle,
    this.duration,
    this.orderIndex,
  });

  factory LessonProgress.fromJson(Map<String, dynamic> json) {
    final progressIdVal = json['ProgressID'] ?? json['progressId'];
    final int? progressId = progressIdVal == null ? null : int.tryParse(progressIdVal.toString());

    final enrollmentIdVal = json['EnrollmentID'] ?? json['enrollmentId'];
    final int? enrollmentId = enrollmentIdVal == null ? null : int.tryParse(enrollmentIdVal.toString());

    final lessonIdVal = json['LessonID'] ?? json['lessonId'];
    final int? lessonId = lessonIdVal == null ? null : int.tryParse(lessonIdVal.toString());

    final watchedVal = json['WatchedPercentage'] ?? json['watchedPercentage'];
    final double? watchedPercentage = watchedVal == null ? null : double.tryParse(watchedVal.toString());

    // Handle boolean conversion from 1/0 or true/false
    final completedVal = json['IsCompleted'] ?? json['isCompleted'];
    final bool isCompleted = completedVal == 1 || completedVal == true;

    final rawLastWatched = json['LastWatchedAt'] ?? json['lastWatchedAt'];
    DateTime? lastWatchedAt;
    if (rawLastWatched != null) {
      try {
        lastWatchedAt = DateTime.parse(rawLastWatched.toString());
      } catch (_) {
        lastWatchedAt = null;
      }
    }
    
    final orderIndexVal = json['OrderIndex'] ?? json['orderIndex'];
    final int? orderIndex = orderIndexVal == null ? null : int.tryParse(orderIndexVal.toString());

    return LessonProgress(
      progressId: progressId,
      enrollmentId: enrollmentId,
      lessonId: lessonId,
      watchedPercentage: watchedPercentage,
      isCompleted: isCompleted,
      lastWatchedAt: lastWatchedAt,
      lessonTitle: (json['LessonTitle'] ?? json['lessonTitle'] )?.toString(),
      duration: (json['Duration'] ?? json['duration'])?.toString(),
      orderIndex: orderIndex,
    );
  }

  Map<String, dynamic> toJson({bool forBackend = true}) {
    final map = <String, dynamic>{
      if (forBackend && progressId != null) 'ProgressID': progressId,
      if (enrollmentId != null) 'EnrollmentID': enrollmentId,
      if (lessonId != null) 'LessonID': lessonId,
      if (watchedPercentage != null) 'WatchedPercentage': watchedPercentage,
      'IsCompleted': isCompleted,
      if (lastWatchedAt != null) 'LastWatchedAt': lastWatchedAt!.toIso8601String(),
    };
    return map;
  }

  LessonProgress copyWith({
    int? progressId,
    int? enrollmentId,
    int? lessonId,
    double? watchedPercentage,
    bool? isCompleted,
    DateTime? lastWatchedAt,
    String? lessonTitle,
    String? duration,
    int? orderIndex,
  }) {
    return LessonProgress(
      progressId: progressId ?? this.progressId,
      enrollmentId: enrollmentId ?? this.enrollmentId,
      lessonId: lessonId ?? this.lessonId,
      watchedPercentage: watchedPercentage ?? this.watchedPercentage,
      isCompleted: isCompleted ?? this.isCompleted,
      lastWatchedAt: lastWatchedAt ?? this.lastWatchedAt,
      lessonTitle: lessonTitle ?? this.lessonTitle,
      duration: duration ?? this.duration,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }

  @override
  String toString() {
    return 'LessonProgress(progressId: $progressId, enrollmentId: $enrollmentId, lessonId: $lessonId, watchedPercentage: $watchedPercentage, isCompleted: $isCompleted, lastWatchedAt: $lastWatchedAt, lessonTitle: $lessonTitle)';
  }
}
