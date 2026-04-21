const db = require('../config/db');

// Lấy tất cả các categories
exports.getAllCategories = (callback) => {
    db.query('SELECT * FROM categories', (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results);
    });
};

// Lấy thông tin category theo ID
exports.getCategoryById = (categoryId, callback) => {
    db.query('SELECT * FROM categories WHERE CategoryID = ?', [categoryId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        if (results.length === 0) {
            return callback(new Error('Category không tồn tại'), null);
        }
        callback(null, results[0]);
    });
};

// Tạo một category mới
exports.createCategory = (categoryData, callback) => {
    const { CategoryName, ParentCategoryID } = categoryData;
    db.query(
        'INSERT INTO categories (CategoryName, ParentCategoryID) VALUES (?, ?)',
        [CategoryName, ParentCategoryID],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { CategoryID: results.insertId, CategoryName, ParentCategoryID });
        }
    );
};

// Cập nhật thông tin category
exports.updateCategory = (categoryId, categoryData, callback) => {
    const { CategoryName, ParentCategoryID } = categoryData;
    db.query(
        'UPDATE categories SET CategoryName = ?, ParentCategoryID = ? WHERE CategoryID = ?',
        [CategoryName, ParentCategoryID, categoryId],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { CategoryID: categoryId, CategoryName, ParentCategoryID });
        }
    );
};

// Xóa một category
exports.deleteCategory = (categoryId, callback) => {
    db.query('DELETE FROM categories WHERE CategoryID = ?', [categoryId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, { message: 'Category đã được xóa thành công' });
    });
};