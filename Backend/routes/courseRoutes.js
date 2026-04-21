const express = require('express');
const courseController = require('../controllers/courseController');

const router = express.Router();

// Route để lấy danh sách tất cả các courses
router.get('/courses', courseController.getAllCourses);

// Route để lấy thông tin course theo ID
router.get('/courses/:id', courseController.getCourseById);

// Route để tạo một course mới
router.post('/courses', courseController.createCourse);

// Route để cập nhật thông tin course
router.put('/courses/:id', courseController.updateCourse);

// Route để xóa một course
router.delete('/courses/:id', courseController.deleteCourse);

// Lấy các khóa học theo CategoryID
router.get('/courses/category/:categoryId', courseController.getCoursesByCategoryId);

module.exports = router;