import 'package:flutter/material.dart';
import 'package:app_fluter_e_learning_oline/repositories/enrollment_repository.dart';
import 'package:app_fluter_e_learning_oline/repositories/lesson_progress_repository.dart';
import 'package:app_fluter_e_learning_oline/model/lesson_progress_model.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';
import 'package:app_fluter_e_learning_oline/utils/data.dart';
import 'package:app_fluter_e_learning_oline/widgets/video_history_item.dart';
import 'package:app_fluter_e_learning_oline/model/enrollment_model.dart';
import 'package:app_fluter_e_learning_oline/pages/course_video_player_page.dart';

class WatchedVideosHistoryPage extends StatefulWidget {
  const WatchedVideosHistoryPage({Key? key}) : super(key: key);

  @override
  State<WatchedVideosHistoryPage> createState() => _WatchedVideosHistoryPageState();
}

class _WatchedVideosHistoryPageState extends State<WatchedVideosHistoryPage> {
  final _enrollmentRepo = EnrollmentRepository();
  final _progressRepo = LessonProgressRepository();
  late Future<List<LessonProgress>> _watchedVideosFuture;
  Map<int, Enrollment> _enrollmentById = {};

  @override
  void initState() {
    super.initState();
    _watchedVideosFuture = Future.value([]); // Start with an empty list
    _loadWatchedVideos();
  }

  Future<void> _loadWatchedVideos() async {
    final userId = await getUserId(); // Use the safe getter

    if (userId == null) {
      print("No logged-in user found. Displaying empty history.");
      if (mounted) {
        setState(() {
          _watchedVideosFuture = Future.value([]);
        });
      }
      return;
    }

    // If user is found, create a future to fetch the data
    final future = () async {
      try {
        final enrollments = await _enrollmentRepo.getEnrollmentsByUserId(userId);
        final enrollmentMap = {
          for (final e in enrollments)
            if (e.id != null) e.id!: e
        };

        List<LessonProgress> allWatchedVideos = [];
        for (var enrollment in enrollments) {
          if (enrollment.id != null) {
            try {
              final progress = await _progressRepo.getProgressByEnrollmentId(enrollment.id!);
              final watched = progress.where((p) => (p.watchedPercentage ?? 0) > 0).toList();
              allWatchedVideos.addAll(watched);
            } catch (e) {
              print('Error loading progress for enrollment ${enrollment.id}: $e');
            }
          }
        }

        allWatchedVideos.sort((a, b) {
          final dateA = a.lastWatchedAt ?? DateTime(1970);
          final dateB = b.lastWatchedAt ?? DateTime(1970);
          return dateB.compareTo(dateA);
        });

        if (mounted) {
          setState(() {
            _enrollmentById = enrollmentMap;
          });
        }

        return allWatchedVideos;
      } catch (e) {
        print('Error loading watched videos: $e');
        throw Exception('Failed to load watched videos');
      }
    }();

    if (mounted) {
      setState(() {
        _watchedVideosFuture = future;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBgColor,
      appBar: AppBar(
        backgroundColor: AppColor.appBarColor,
        title: Text(
          'Lịch sử video đã xem',
          style: TextStyle(color: AppColor.textColor),
        ),
        iconTheme: const IconThemeData(color: AppColor.mainColor),
        elevation: 0,
      ),
      body: FutureBuilder<List<LessonProgress>>(
        future: _watchedVideosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Không thể tải dữ liệu',
                    style: TextStyle(color: AppColor.labelColor),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadWatchedVideos,
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          final watchedVideos = snapshot.data ?? [];

          if (watchedVideos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.video_collection_outlined,
                    size: 64,
                    color: AppColor.labelColor.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Chưa có video nào được xem',
                    style: TextStyle(
                      color: AppColor.labelColor,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadWatchedVideos,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              itemCount: watchedVideos.length,
              itemBuilder: (context, index) {
                final video = watchedVideos[index];
                return VideoHistoryItem(
                  progress: video,
                  onResume: () {
                    final enrollment = _enrollmentById[video.enrollmentId ?? -1];
                    final courseId = enrollment?.courseId;
                    if (courseId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Không xác định được khóa học cho video này'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CourseVideoPlayerPage(
                          courseId: courseId,
                          enrollmentId: enrollment!.id!,
                          initialLessonId: video.lessonId,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}