const enrollmentModel = require('../models/enrollmentModel');

// Lấy tất cả các enrollments
exports.getAllEnrollments = (req, res) => {
    enrollmentModel.getAllEnrollments((err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(results);
    });
};

// Lấy thông tin enrollment theo ID
exports.getEnrollmentById = (req, res) => {
    const enrollmentId = req.params.id;
    enrollmentModel.getEnrollmentById(enrollmentId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        if (!result) {
            return res.status(404).json({ message: 'Enrollment không tồn tại' });
        }
        res.json(result);
    });
};

// Tạo một enrollment mới
exports.createEnrollment = (req, res) => {
    const enrollmentData = req.body;
    enrollmentModel.createEnrollment(enrollmentData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(201).json(result);
    });
};

// Cập nhật thông tin enrollment
exports.updateEnrollment = (req, res) => {
    const enrollmentId = req.params.id;
    const enrollmentData = req.body;
    enrollmentModel.updateEnrollment(enrollmentId, enrollmentData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Xóa một enrollment
exports.deleteEnrollment = (req, res) => {
    const enrollmentId = req.params.id;
    enrollmentModel.deleteEnrollment(enrollmentId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Lấy enrollments theo UserID
exports.getEnrollmentsByUserId = (req, res) => {
    const userId = req.params.userId;
    enrollmentModel.getEnrollmentsByUserId(userId, (err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(results);
    });
};

// Kiểm tra enrollment của user cho course cụ thể
exports.checkEnrollment = (req, res) => {
    const { userId, courseId } = req.params;
    enrollmentModel.checkEnrollment(userId, courseId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json({
            isEnrolled: !!result,
            enrollment: result
        });
    });
};

// Cập nhật CurrentLessonID
exports.updateCurrentLesson = (req, res) => {
    const enrollmentId = req.params.id;
    const { lessonId } = req.body;
    
    if (!lessonId) {
        return res.status(400).json({ message: 'Thiếu lessonId' });
    }
    
    enrollmentModel.updateCurrentLesson(enrollmentId, lessonId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Lấy enrollments theo UserID
exports.getEnrollmentsByUserId = (req, res) => {
    const userId = req.params.userId;
    enrollmentModel.getEnrollmentsByUserId(userId, (err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(results);
    });
};

// Kiểm tra enrollment
exports.checkEnrollment = (req, res) => {
    const { userId, courseId } = req.params;
    enrollmentModel.checkEnrollment(userId, courseId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json({ 
            enrolled: result !== null,
            enrollment: result
        });
    });
};

// Cập nhật CurrentLessonID
exports.updateCurrentLesson = (req, res) => {
    const enrollmentId = req.params.id;
    const { lessonId } = req.body;
    
    enrollmentModel.updateCurrentLesson(enrollmentId, lessonId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};