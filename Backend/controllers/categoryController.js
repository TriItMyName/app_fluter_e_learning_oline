const categoryModel = require('../models/categoryModel');

// Lấy tất cả các categories
exports.getAllCategories = (req, res) => {
    categoryModel.getAllCategories((err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(results);
    });
};

// Lấy thông tin category theo ID
exports.getCategoryById = (req, res) => {
    const categoryId = req.params.id;
    categoryModel.getCategoryById(categoryId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        if (!result) {
            return res.status(404).json({ message: 'Category không tồn tại' });
        }
        res.json(result);
    });
};

// Tạo một category mới
exports.createCategory = (req, res) => {
    const categoryData = req.body;
    categoryModel.createCategory(categoryData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(201).json(result);
    });
};

// Cập nhật thông tin category
exports.updateCategory = (req, res) => {
    const categoryId = req.params.id;
    const categoryData = req.body;
    categoryModel.updateCategory(categoryId, categoryData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Xóa một category
exports.deleteCategory = (req, res) => {
    const categoryId = req.params.id;
    categoryModel.deleteCategory(categoryId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};