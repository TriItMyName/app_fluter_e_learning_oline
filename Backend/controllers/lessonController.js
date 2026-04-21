const lessonModel = require('../models/lessonModel');

// Lấy tất cả các lessons
exports.getAllLessons = (req, res) => {
    lessonModel.getAllLessons((err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(results);
    });
};

// Lấy thông tin lesson theo ID
exports.getLessonById = (req, res) => {
    const lessonId = req.params.id;
    lessonModel.getLessonById(lessonId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        if (!result) {
            return res.status(404).json({ message: 'Lesson không tồn tại' });
        }
        res.json(result);
    });
};

// Lấy các lessons theo CourseID
exports.getLessonsByCourseId = (req, res) => {
    const courseId = req.params.courseId;
    
    lessonModel.getLessonsByCourseId(courseId, (err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err.message || err });
        }
        if (!results || results.length === 0) {
            return res.status(404).json({ message: 'Không có lesson nào thuộc course này' });
        }
        
        res.status(200).json(results);
    });
};

// Tạo một lesson mới
exports.createLesson = (req, res) => {
    const lessonData = req.body;
    lessonModel.createLesson(lessonData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(201).json(result);
    });
};

// Cập nhật thông tin lesson
exports.updateLesson = (req, res) => {
    const lessonId = req.params.id;
    const lessonData = req.body;
    lessonModel.updateLesson(lessonId, lessonData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Xóa một lesson
exports.deleteLesson = (req, res) => {
    const lessonId = req.params.id;
    lessonModel.deleteLesson(lessonId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Lấy lesson đầu tiên của một course
exports.getFirstLessonByCourseId = (req, res) => {
    const courseId = req.params.courseId;
    
    lessonModel.getFirstLessonByCourseId(courseId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err.message || err });
        }
        res.json(result);
    });
};