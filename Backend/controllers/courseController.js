const courseModel = require('../models/courseModel');

// Lấy tất cả các courses
exports.getAllCourses = (req, res) => {
    courseModel.getAllCourses((err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(results);
    });
};

// Lấy thông tin course theo ID
exports.getCourseById = (req, res) => {
    const courseId = req.params.id;
    courseModel.getCourseById(courseId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        if (!result) {
            return res.status(404).json({ message: 'Course không tồn tại' });
        }
        res.json(result);
    });
};

// Tạo một course mới
exports.createCourse = (req, res) => {
    const courseData = req.body;
    courseModel.createCourse(courseData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(201).json(result);
    });
};

// Cập nhật thông tin course
exports.updateCourse = (req, res) => {
    const courseId = req.params.id;
    const courseData = req.body;
    courseModel.updateCourse(courseId, courseData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Xóa một course
exports.deleteCourse = (req, res) => {
    const courseId = req.params.id;
    courseModel.deleteCourse(courseId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Lấy các khóa học theo CategoryID
exports.getCoursesByCategoryId = (req, res) => {
    const categoryId = req.params.categoryId; // Lấy CategoryID từ URL
    
    courseModel.getCoursesByCategoryId(categoryId, (err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err.message || err });
        }
        if (!results || results.length === 0) {
            return res.status(404).json({ message: 'Không có khóa học nào thuộc danh mục này' });
        }
        
        res.status(200).json(results); // Trả về danh sách khóa học
    });
};