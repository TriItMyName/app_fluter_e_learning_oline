const express = require('express');
const enrollmentController = require('../controllers/enrollmentController');

const router = express.Router();

// Route để lấy danh sách tất cả các enrollments
router.get('/enrollments', enrollmentController.getAllEnrollments);

// Route để lấy thông tin enrollment theo ID
router.get('/enrollments/:id', enrollmentController.getEnrollmentById);

// Route để tạo một enrollment mới
router.post('/enrollments', enrollmentController.createEnrollment);

// Route để cập nhật thông tin enrollment
router.put('/enrollments/:id', enrollmentController.updateEnrollment);

// Route để xóa một enrollment
router.delete('/enrollments/:id', enrollmentController.deleteEnrollment);

// Route để lấy enrollments theo UserID
router.get('/enrollments/user/:userId', enrollmentController.getEnrollmentsByUserId);

// Route để kiểm tra enrollment của user cho course cụ thể
router.get('/enrollments/check/:userId/:courseId', enrollmentController.checkEnrollment);

// Route để cập nhật CurrentLessonID
router.put('/enrollments/:id/current-lesson', enrollmentController.updateCurrentLesson);

module.exports = router;