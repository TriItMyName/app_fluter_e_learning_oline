import 'package:app_fluter_e_learning_oline/repositories/lesson_progress_repository.dart';
import 'package:app_fluter_e_learning_oline/model/lesson_progress_model.dart';

class VideoWatchService {
  final LessonProgressRepository _progressRepository = LessonProgressRepository();

  /// Calculate watched duration in seconds from percentage and total duration
  int calculateWatchedSeconds(String? totalDuration, double? watchedPercentage) {
    if (totalDuration == null || 
        watchedPercentage == null || 
        watchedPercentage == 0) {
      return 0;
    }

    try {
      final totalSeconds = _parseDurationToSeconds(totalDuration);
      final watchedSeconds = (totalSeconds * watchedPercentage / 100).toInt();
      return watchedSeconds;
    } catch (_) {
      return 0;
    }
  }

  /// Parse duration string (MM:SS, HH:MM:SS, or seconds) to total seconds
  int _parseDurationToSeconds(String duration) {
    try {
      final parts = duration.split(':');
      int totalSeconds = 0;

      if (parts.length == 3) {
        // HH:MM:SS format
        totalSeconds = int.tryParse(parts[0])! * 3600 +
            int.tryParse(parts[1])! * 60 +
            int.tryParse(parts[2])!;
      } else if (parts.length == 2) {
        // MM:SS format
        totalSeconds = int.tryParse(parts[0])! * 60 + int.tryParse(parts[1])!;
      } else {
        // Assume seconds
        totalSeconds = int.tryParse(duration) ?? 0;
      }

      return totalSeconds;
    } catch (_) {
      return 0;
    }
  }

  /// Format seconds to MM:SS or HH:MM:SS
  String formatSeconds(int seconds) {
    if (seconds < 0) return '0:00';

    if (seconds >= 3600) {
      final hours = seconds ~/ 3600;
      final minutes = (seconds % 3600) ~/ 60;
      final secs = seconds % 60;
      return '$hours:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    } else {
      final minutes = seconds ~/ 60;
      final secs = seconds % 60;
      return '$minutes:${secs.toString().padLeft(2, '0')}';
    }
  }

  /// Get current playback position from saved progress
  Duration getResumePosition(LessonProgress progress) {
    if (progress.duration == null || progress.watchedPercentage == null) {
      return Duration.zero;
    }

    final watchedSeconds = calculateWatchedSeconds(
      progress.duration,
      progress.watchedPercentage,
    );

    return Duration(seconds: watchedSeconds);
  }

  /// Update progress after watching video
  Future<void> updateWatchProgress({
    required int enrollmentId,
    required int lessonId,
    required double watchedPercentage,
    required bool isCompleted,
  }) async {
    try {
      final progress = LessonProgress(
        enrollmentId: enrollmentId,
        lessonId: lessonId,
        watchedPercentage: watchedPercentage,
        isCompleted: isCompleted,
        lastWatchedAt: DateTime.now(),
      );

      await _progressRepository.updateProgress(progress);
    } catch (e) {
      print('Error updating watch progress: $e');
      throw Exception('Failed to update watch progress');
    }
  }
}