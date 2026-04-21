class Video {
  final int? id;
  final String title;
  final String VideoUrl;

  Video({this.id, required this.title, required this.VideoUrl});

  factory Video.fromJson(Map<String, dynamic> json) {
    final String? videoFile = json['VideoURL'] as String?;

    return Video(
      id: json['LessonID'] as int?,
      title: json['LessonTitle'] as String,
      VideoUrl: (videoFile != null && videoFile.trim().isNotEmpty)
          ? 'video/$videoFile'
          : 'video/default_video.mp4',
    );
  }
}
