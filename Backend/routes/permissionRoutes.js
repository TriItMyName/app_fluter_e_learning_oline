const express = require('express');
const permissionController = require('../controllers/permissionController');

const router = express.Router();

// Route để lấy danh sách tất cả các permissions
router.get('/permissions', permissionController.getAllPermissions);

// Route để lấy thông tin permission theo ID
router.get('/permissions/:id', permissionController.getPermissionById);

// Route để tạo một permission mới
router.post('/permissions', permissionController.createPermission);

// Route để cập nhật thông tin permission
router.put('/permissions/:id', permissionController.updatePermission);

// Route để xóa một permission
router.delete('/permissions/:id', permissionController.deletePermission);

module.exports = router;