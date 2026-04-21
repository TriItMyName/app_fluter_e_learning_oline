const lessonProgressModel = require('../models/lesson_progressModel');

// Lấy tiến trình học của một enrollment
exports.getProgressByEnrollmentId = (req, res) => {
    const enrollmentId = req.params.enrollmentId;
    
    lessonProgressModel.getProgressByEnrollmentId(enrollmentId, (err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(results);
    });
};

// Lấy tiến trình học cụ thể của một lesson trong enrollment
exports.getProgressByEnrollmentAndLesson = (req, res) => {
    const { enrollmentId, lessonId } = req.params;
    
    lessonProgressModel.getProgressByEnrollmentAndLesson(enrollmentId, lessonId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        if (!result) {
            return res.status(404).json({ message: 'Không tìm thấy tiến trình học' });
        }
        res.json(result);
    });
};

// Cập nhật tiến trình học
exports.updateProgress = (req, res) => {
    const progressData = req.body;
    
    // Validate required fields
    if (!progressData.EnrollmentID || !progressData.LessonID) {
        return res.status(400).json({ 
            message: 'Thiếu thông tin bắt buộc', 
            required: ['EnrollmentID', 'LessonID'] 
        });
    }

    lessonProgressModel.updateProgress(progressData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Đánh dấu lesson hoàn thành
exports.markLessonCompleted = (req, res) => {
    const { enrollmentId, lessonId } = req.params;
    
    lessonProgressModel.markLessonCompleted(enrollmentId, lessonId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Lấy thống kê tiến trình học của một enrollment
exports.getProgressStats = (req, res) => {
    const enrollmentId = req.params.enrollmentId;
    
    lessonProgressModel.getProgressStats(enrollmentId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Xóa tiến trình học
exports.deleteProgress = (req, res) => {
    const { enrollmentId, lessonId } = req.params;
    
    lessonProgressModel.deleteProgress(enrollmentId, lessonId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};