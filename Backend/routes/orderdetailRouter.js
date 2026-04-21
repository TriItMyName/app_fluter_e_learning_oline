const express = require('express');
const router = express.Router();
const orderDetailController = require('../controllers/orderdetailsController');

// Lấy tất cả các chi tiết đơn hàng
router.get('/orderdetail', orderDetailController.getAllOrderDetails);

// Lấy chi tiết đơn hàng theo ID
router.get('/orderdetail/:id', orderDetailController.getOrderDetailById);

// Tạo một chi tiết đơn hàng mới
router.post('/orderdetail', orderDetailController.createOrderDetail);

// Cập nhật chi tiết đơn hàng
router.put('/orderdetail/:id', orderDetailController.updateOrderDetail);

// Xóa một chi tiết đơn hàng
router.delete('/orderdetail/:id', orderDetailController.deleteOrderDetail);

// Lấy tất cả các chi tiết đơn hàng theo ID đơn hàng
router.get('/orderdetail/order/:id', orderDetailController.getOrderDetailsByOrderId);
module.exports = router;