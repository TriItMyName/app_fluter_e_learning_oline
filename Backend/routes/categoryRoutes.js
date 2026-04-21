const express = require('express');
const categoryController = require('../controllers/categoryController');

const router = express.Router();

// Route để lấy danh sách tất cả các categories
router.get('/categories', categoryController.getAllCategories);

// Route để lấy thông tin category theo ID
router.get('/categories/:id', categoryController.getCategoryById);

// Route để tạo một category mới
router.post('/categories', categoryController.createCategory);

// Route để cập nhật thông tin category
router.put('/categories/:id', categoryController.updateCategory);

// Route để xóa một category
router.delete('/categories/:id', categoryController.deleteCategory);

module.exports = router;