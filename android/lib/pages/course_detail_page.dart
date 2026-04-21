import 'package:app_fluter_e_learning_oline/model/course_model.dart';
import 'package:app_fluter_e_learning_oline/model/lesson_model.dart';
import 'package:app_fluter_e_learning_oline/pages/course_video_player_page.dart';
import 'package:app_fluter_e_learning_oline/repositories/course_repository.dart';
import 'package:app_fluter_e_learning_oline/repositories/lesson_repository.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';
import 'package:flutter/material.dart';

class CourseDetailPage extends StatefulWidget {
  final int courseId;
  final int? enrollmentId; // Make enrollmentId nullable

  const CourseDetailPage({
    Key? key,
    required this.courseId,
    this.enrollmentId, // It's now optional
  }) : super(key: key);

  @override
  _CourseDetailPageState createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  final CourseRepository _courseRepository = CourseRepository();
  final LessonRepository _lessonRepository = LessonRepository();

  late Future<void> _dataFuture;
  Course? _course;
  List<Lesson> _lessons = [];
  bool _isEnrolled = false;

  @override
  void initState() {
    super.initState();
    _isEnrolled = widget.enrollmentId != null;
    _dataFuture = _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      // Always fetch course and lessons for testing
      final course = await _courseRepository.getCourseById(widget.courseId);
      final lessons = await _lessonRepository.getLessonsByCourseId(widget.courseId);
      
      if (mounted) {
        setState(() {
          _course = course;
          _lessons = lessons;
          _lessons.sort((a, b) => (a.orderIndex ?? 0).compareTo(b.orderIndex ?? 0));
        });
      }
    } catch (e) {
      throw Exception('Failed to load course data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBgColor,
      body: FutureBuilder<void>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || _course == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Không thể tải dữ liệu khóa học. Vui lòng thử lại.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColor.labelColor),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _dataFuture = _fetchData();
                        });
                      },
                      child: const Text('Thử lại'),
                    )
                  ],
                ),
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              _buildSliverAppBar(),
              _buildCourseInfo(),
              _buildLessonList(), // Always show lesson list for testing
            ],
          );
        },
      ),
    );
  }

  SliverAppBar _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200.0,
      floating: false,
      pinned: true,
      backgroundColor: AppColor.appBarColor,
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          _course!.courseName,
          style: const TextStyle(color: Colors.white, fontSize: 16.0),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: true,
        background: Image.network(
          _course!.imageUrl ?? 'https://via.placeholder.com/400x200',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: Colors.grey[800],
            child: Icon(Icons.image_not_supported, color: Colors.grey[600], size: 50),
          ),
        ),
      ),
    );
  }

  Widget _buildCourseInfo() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _course!.courseName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColor.textColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _course!.description ?? 'Không có mô tả cho khóa học này.',
              style: const TextStyle(fontSize: 15, color: AppColor.labelColor, height: 1.5),
            ),
            const SizedBox(height: 20),
            const Divider(color: Colors.white24),
            const SizedBox(height: 12),
            Text(
              'Danh sách bài học (${_lessons.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColor.textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonList() {
    if (_lessons.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40.0),
          child: Center(
            child: Text(
              'Chưa có bài học nào trong khóa học này.',
              style: TextStyle(color: AppColor.textColor),
            ),
          ),
        ),
      );
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final lesson = _lessons[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Column(
              children: [
                ListTile(
                  leading: Text(
                    "${index + 1}",
                    style: const TextStyle(fontSize: 18, color: AppColor.labelColor),
                  ),
                  title: Text(
                    lesson.lessonTitle,
                    style: const TextStyle(color: AppColor.textColor, fontSize: 16),
                  ),
                  subtitle: lesson.duration != null && lesson.duration!.isNotEmpty
                    ? Text(
                        lesson.duration!,
                        style: const TextStyle(color: AppColor.textColor),
                      )
                    : null,
                  trailing: const Icon(Icons.play_circle_fill_rounded, color: AppColor.primary, size: 30),
                  onTap: () {
                    if(widget.enrollmentId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Bạn cần đăng ký để xem bài học này.')),
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CourseVideoPlayerPage(
                          courseId: widget.courseId,
                          enrollmentId: widget.enrollmentId!,
                          initialLessonId: lesson.id,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(color: Colors.white12, height: 1, indent: 16, endIndent: 16),
              ],
            ),
          );
        },
        childCount: _lessons.length,
      ),
    );
  }
}
