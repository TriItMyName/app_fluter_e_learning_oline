const express = require('express');
const router = express.Router();
const orderController = require('../controllers/ordersController');

// Lấy tất cả các đơn hàng
router.get('/orders', orderController.getAllOrders);

// Lấy thông tin đơn hàng theo ID
router.get('/orders/:id', orderController.getOrderById);

// Tạo một đơn hàng mới
router.post('/orders', orderController.createOrder);

// Cập nhật thông tin đơn hàng
router.put('/orders/:id', orderController.updateOrder);

// Xóa một đơn hàng
router.delete('/orders/:id', orderController.deleteOrder);

// Lọc đơn hàng theo tiêu chí
router.get('/orders/filter', orderController.filterOrders)

// Lấy tất cả các đơn hàng kèm tên người dùng
router.get('/orders-with-users', orderController.getAllOrdersWithUserName);

// Lấy thông tin đơn hàng kèm tên người dùng theo OrderID
router.get('/orders-with-user/:id', orderController.getOrderWithUserNameById);

// Cập nhật trạng thái đơn hàng
router.put('/orders/:id/status', orderController.updateOrderStatus);

//Lấy danh sách đơn hàng theo Status = 'Đã xử lý' theo UserID
router.get('/orders/processed/:id', orderController.getProcessedOrders);

module.exports = router;