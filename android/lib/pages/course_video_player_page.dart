import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:app_fluter_e_learning_oline/model/lesson_model.dart';
import 'package:app_fluter_e_learning_oline/model/lesson_progress_model.dart';
import 'package:app_fluter_e_learning_oline/repositories/lesson_repository.dart';
import 'package:app_fluter_e_learning_oline/repositories/lesson_progress_repository.dart';
import 'package:app_fluter_e_learning_oline/services/video_watch_service.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';

class CourseVideoPlayerPage extends StatefulWidget {
  final int courseId;
  final int enrollmentId;
  final int? initialLessonId;

  const CourseVideoPlayerPage({
    Key? key,
    required this.courseId,
    required this.enrollmentId,
    this.initialLessonId,
  }) : super(key: key);

  @override
  State<CourseVideoPlayerPage> createState() => _CourseVideoPlayerPageState();
}

class _CourseVideoPlayerPageState extends State<CourseVideoPlayerPage> {
  final LessonRepository _lessonRepository = LessonRepository();
  final LessonProgressRepository _progressRepository = LessonProgressRepository();
  final VideoWatchService _videoService = VideoWatchService();

  late Future<void> _initFuture;
  List<Lesson> _lessons = [];
  Map<int, LessonProgress> _lessonIdToProgress = {};
  int _currentIndex = 0;

  VideoPlayerController? _controller;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _initFuture = _initialize();
    WakelockPlus.enable();
  }

  Future<void> _initialize() async {
    // Load lessons for course
    final lessons = await _lessonRepository.getLessonsByCourseId(widget.courseId);
    lessons.sort((a, b) => (a.orderIndex ?? 0).compareTo(b.orderIndex ?? 0));

    // Load progress for this enrollment
    final progresses = await _progressRepository.getProgressByEnrollmentId(widget.enrollmentId);
    final progressMap = {for (final p in progresses) (p.lessonId ?? -1): p};

    // Determine initial index
    int initialIndex = 0;
    if (widget.initialLessonId != null) {
      final idx = lessons.indexWhere((l) => l.id == widget.initialLessonId);
      if (idx != -1) initialIndex = idx;
    } else {
      // Try resume from currentLessonId in progresses (max lastWatchedAt)
      progresses.sort((a, b) => (b.lastWatchedAt ?? DateTime(1970)).compareTo(a.lastWatchedAt ?? DateTime(1970)));
      if (progresses.isNotEmpty) {
        final latestLessonId = progresses.first.lessonId;
        final idx = lessons.indexWhere((l) => l.id == latestLessonId);
        if (idx != -1) initialIndex = idx;
      }
    }

    _lessons = lessons;
    _lessonIdToProgress = progressMap.map((key, value) => MapEntry(key as int, value));
    _currentIndex = initialIndex;

    await _loadCurrentVideo();
  }

  Future<void> _loadCurrentVideo() async {
    final lesson = _lessons[_currentIndex];
    final videoUrl = lesson.videoUrl;
    if (videoUrl == null || videoUrl.isEmpty) {
      throw Exception('Video URL not found for lesson');
    }

    // Dispose previous controller
    final old = _controller;
    _controller = null;
    await old?.dispose();

    final controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
    await controller.initialize();

    // Seek to resume if exists
    final progress = _lessonIdToProgress[lesson.id ?? -1];
    if (progress != null) {
      final resume = _videoService.getResumePosition(progress);
      await controller.seekTo(resume);
    }

    setState(() {
      _controller = controller;
    });

    controller.addListener(_onPositionChanged);
    controller.play();
  }

  void _onPositionChanged() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    final position = controller.value.position;
    final duration = controller.value.duration;
    if (duration.inSeconds <= 0) return;

    final watchedPercentage = (position.inSeconds / duration.inSeconds) * 100;
    if (position.inSeconds % 10 == 0) {
      _saveProgress(watchedPercentage.clamp(0, 100));
    }

    // Auto next when finished
    if (controller.value.isInitialized &&
        position >= duration &&
        _currentIndex < _lessons.length - 1) {
      _goNext();
    }
  }

  Future<void> _saveProgress(double watchedPercentage) async {
    if (_isSaving) return;
    final currentLesson = _lessons[_currentIndex];
    try {
      _isSaving = true;
      final isCompleted = watchedPercentage >= 95;

      final existing = _lessonIdToProgress[currentLesson.id ?? -1];
      final progressToSave = (existing ?? LessonProgress(
        enrollmentId: widget.enrollmentId,
        lessonId: currentLesson.id,
      )).copyWith(
        watchedPercentage: watchedPercentage,
        isCompleted: isCompleted,
        lastWatchedAt: DateTime.now(),
      );

      await _progressRepository.updateProgress(progressToSave);
      _lessonIdToProgress[currentLesson.id ?? -1] = progressToSave;
    } catch (_) {
    } finally {
      _isSaving = false;
    }
  }

  Future<void> _goToIndex(int index) async {
    if (index < 0 || index >= _lessons.length) return;
    setState(() {
      _currentIndex = index;
    });
    await _loadCurrentVideo();
  }

  Future<void> _goNext() => _goToIndex(_currentIndex + 1);
  Future<void> _goPrev() => _goToIndex(_currentIndex - 1);

  @override
  void dispose() {
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      final position = controller.value.position;
      final duration = controller.value.duration;
      if (duration.inSeconds > 0) {
        final watchedPercentage = (position.inSeconds / duration.inSeconds) * 100;
        _saveProgress(watchedPercentage.clamp(0, 100));
      }
    }
    _controller?.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          _lessons.isNotEmpty ? (_lessons[_currentIndex].lessonTitle) : 'Khoá học',
          style: const TextStyle(color: Colors.white),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: _currentIndex > 0 ? _goPrev : null,
            icon: const Icon(Icons.skip_previous),
            color: Colors.white,
          ),
          IconButton(
            onPressed: _currentIndex < _lessons.length - 1 ? _goNext : null,
            icon: const Icon(Icons.skip_next),
            color: Colors.white,
          ),
        ],
        elevation: 0,
      ),
      body: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final controller = _controller;
          if (controller == null || !controller.value.isInitialized) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          controller.value.isPlaying ? controller.pause() : controller.play();
                        });
                      },
                      icon: Icon(
                        controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                        color: AppColor.primary,
                        size: 36,
                      ),
                    ),
                  ],
                ),
              ),
              VideoProgressIndicator(
                controller,
                allowScrubbing: true,
                colors: VideoProgressColors(
                  playedColor: AppColor.primary,
                  bufferedColor: AppColor.primary.withOpacity(0.5),
                  backgroundColor: Colors.grey.withOpacity(0.3),
                ),
              ),
              Expanded(
                child: Container(
                  color: Colors.black,
                  child: ListView.builder(
                    itemCount: _lessons.length,
                    itemBuilder: (context, index) {
                      final lesson = _lessons[index];
                      final progress = _lessonIdToProgress[lesson.id ?? -1];
                      final isCurrent = index == _currentIndex;
                      return ListTile(
                        selected: isCurrent,
                        selectedTileColor: Colors.white10,
                        leading: Icon(
                          isCurrent ? Icons.play_arrow : Icons.video_library_outlined,
                          color: Colors.white,
                        ),
                        title: Text(
                          lesson.lessonTitle,
                          style: const TextStyle(color: Colors.white),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          progress != null
                              ? 'Đã xem ${progress.watchedPercentage?.toStringAsFixed(0) ?? '0'}%'
                              : (lesson.duration ?? ''),
                          style: TextStyle(color: Colors.white70),
                        ),
                        onTap: () => _goToIndex(index),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}


