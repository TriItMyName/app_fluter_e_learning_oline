class Lesson {
  final int? id;
  final int? courseId;
  final String lessonTitle;
  final String? videoUrl;
  final String? duration;
  final int? orderIndex;

  Lesson({
    this.id,
    this.courseId,
    required this.lessonTitle,
    this.videoUrl,
    this.duration,
    this.orderIndex,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    final idVal = json['LessonID'] ?? json['id'] ?? json['lessonId'];
    final int? id = idVal == null ? null : int.tryParse(idVal.toString());

    final courseIdVal = json['CourseID'] ?? json['courseId'];
    final int? courseId = courseIdVal == null ? null : int.tryParse(courseIdVal.toString());

    final orderIndexVal = json['OrderIndex'] ?? json['orderIndex'];
    final int? orderIndex = orderIndexVal == null ? null : int.tryParse(orderIndexVal.toString());

    return Lesson(
      id: id,
      courseId: courseId,
      lessonTitle: (json['LessonTitle'] ?? json['lessonTitle'] ?? '').toString(),
      videoUrl: (json['VideoURL'] ?? json['videoUrl'])?.toString(),
      duration: (json['Duration'] ?? json['duration'])?.toString(),
      orderIndex: orderIndex,
    );
  }

  Map<String, dynamic> toJson({bool forBackend = true}) {
    final map = <String, dynamic>{
      if (forBackend && id != null) 'LessonID': id,
      if (courseId != null) 'CourseID': courseId,
      'LessonTitle': lessonTitle,
      if (videoUrl != null) 'VideoURL': videoUrl,
      if (duration != null) 'Duration': duration,
      if (orderIndex != null) 'OrderIndex': orderIndex,
    };
    return map;
  }

  Lesson copyWith({
    int? id,
    int? courseId,
    String? lessonTitle,
    String? videoUrl,
    String? duration,
    int? orderIndex,
  }) {
    return Lesson(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      lessonTitle: lessonTitle ?? this.lessonTitle,
      videoUrl: videoUrl ?? this.videoUrl,
      duration: duration ?? this.duration,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }

  @override
  String toString() {
    return 'Lesson(id: $id, courseId: $courseId, lessonTitle: $lessonTitle, videoUrl: $videoUrl, duration: $duration, orderIndex: $orderIndex)';
  }
}
