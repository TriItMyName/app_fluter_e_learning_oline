const usersModel = require('../models/usersModel');

// Lấy tất cả người dùng
exports.getAllUsers = (req, res) => {
    usersModel.getAllUsers((err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json(results);
    });
};


// Lấy thông tin người dùng theo ID
exports.getUserById = (req, res) => {
    const { id } = req.params;

    usersModel.getUserById(id, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json(result);
    });
};


// Tạo một người dùng mới
exports.createUser = (req, res) => {
    const userData = req.body;

    usersModel.createUser(userData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(201).json(result);
    });
};

// Cập nhật thông tin người dùng
exports.updateUser = (req, res) => {
    const { id } = req.params;
    const userData = req.body;

    usersModel.updateUser(id, userData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json(result);
    });
};

// Xóa một người dùng
exports.deleteUser = (req, res) => {
    const { id } = req.params;

    usersModel.deleteUser(id, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json(result);
    });
};