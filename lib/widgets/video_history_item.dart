import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:app_fluter_e_learning_oline/model/lesson_progress_model.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';
import 'package:app_fluter_e_learning_oline/services/video_watch_service.dart';
import 'package:intl/intl.dart';

class VideoHistoryItem extends StatelessWidget {
  final LessonProgress progress;
  final VoidCallback onResume;
  final VideoWatchService _videoService = VideoWatchService();

  VideoHistoryItem({
    Key? key,
    required this.progress,
    required this.onResume,
  }) : super(key: key);

  String _formatDuration(String? durationString) {
    if (durationString == null || durationString.isEmpty) return '0:00';
    try {
      final parts = durationString.split(':');
      if (parts.length >= 2) {
        return durationString;
      }
      // If it's just seconds, convert to MM:SS
      final seconds = int.tryParse(durationString) ?? 0;
      final minutes = seconds ~/ 60;
      final secs = seconds % 60;
      return '${minutes}:${secs.toString().padLeft(2, '0')}';
    } catch (_) {
      return durationString;
    }
  }

  String _calculateWatchedTime(String? totalDuration, double? watchedPercentage) {
    final watchedSeconds = _videoService.calculateWatchedSeconds(
      totalDuration,
      watchedPercentage,
    );
    return _videoService.formatSeconds(watchedSeconds);
  }

  String _formatLastWatchedTime(DateTime? dateTime) {
    if (dateTime == null) return 'Không có dữ liệu';
    
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Vừa xem';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return DateFormat('dd/MM/yyyy').format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    final watchedPercentage = (progress.watchedPercentage ?? 0).toDouble();
    final watchedTime = _calculateWatchedTime(progress.duration, watchedPercentage);
    final totalDuration = _formatDuration(progress.duration);
    final lastWatchedText = _formatLastWatchedTime(progress.lastWatchedAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColor.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Circular progress indicator
            SizedBox(
              width: 100,
              height: 100,
              child: CircularPercentIndicator(
                radius: 50,
                lineWidth: 4,
                percent: watchedPercentage / 100,
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${watchedPercentage.toInt()}%',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColor.textColor,
                      ),
                    ),
                  ],
                ),
                progressColor: AppColor.primary,
                backgroundColor: AppColor.primary.withOpacity(0.2),
              ),
            ),
            const SizedBox(width: 12),
            // Video info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title
                  Text(
                    progress.lessonTitle ?? 'Bài học không xác định',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Duration watched / Total duration
                  Text(
                    '$watchedTime / $totalDuration',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColor.labelColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Last watched time
                  Text(
                    lastWatchedText,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColor.labelColor.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Resume button
                  ElevatedButton(
                    onPressed: onResume,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text(
                      'Tiếp tục',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}