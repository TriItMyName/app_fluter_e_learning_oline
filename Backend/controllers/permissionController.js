const permissionModel = require('../models/permissionModel');

// Lấy tất cả các permissions
exports.getAllPermissions = (req, res) => {
    permissionModel.getAllPermissions((err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(results);
    });
};

// Lấy thông tin permission theo ID
exports.getPermissionById = (req, res) => {
    const permissionId = req.params.id;
    permissionModel.getPermissionById(permissionId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        if (!result) {
            return res.status(404).json({ message: 'Permission không tồn tại' });
        }
        res.json(result);
    });
};

// Tạo một permission mới
exports.createPermission = (req, res) => {
    const permissionData = req.body;
    permissionModel.createPermission(permissionData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(201).json(result);
    });
};

// Cập nhật thông tin permission
exports.updatePermission = (req, res) => {
    const permissionId = req.params.id;
    const permissionData = req.body;
    permissionModel.updatePermission(permissionId, permissionData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};

// Xóa một permission
exports.deletePermission = (req, res) => {
    const permissionId = req.params.id;
    permissionModel.deletePermission(permissionId, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.json(result);
    });
};