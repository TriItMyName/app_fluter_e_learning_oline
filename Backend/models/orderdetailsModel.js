const db = require('../config/db');

// Lấy tất cả các chi tiết đơn hàng
exports.getAllOrderDetails = (callback) => {
    db.query('SELECT * FROM order_details', (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results);
    });
};

// Lấy chi tiết đơn hàng theo ID
exports.getOrderDetailById = (orderDetailId, callback) => {
    db.query('SELECT * FROM order_details WHERE OrderDetailID = ?', [orderDetailId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        if (results.length === 0) {
            return callback(new Error('Chi tiết đơn hàng không tồn tại'), null);
        }
        callback(null, results[0]);
    });
};

// Tạo một chi tiết đơn hàng mới
exports.createOrderDetail = (orderDetailData, callback) => {
    const { OrderID, CourseID, Subtotal } = orderDetailData;
    db.query(
        'INSERT INTO order_details (OrderID, CourseID) VALUES (?, ?)',
        [OrderID, CourseID],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { OrderDetailID: results.insertId, ...orderDetailData });
        }
    );
};

// Cập nhật chi tiết đơn hàng
exports.updateOrderDetail = (orderDetailId, orderDetailData, callback) => {
    const { OrderID, CourseID, Subtotal } = orderDetailData;
    db.query(
        'UPDATE order_details SET OrderID = ?, CourseID = ?, WHERE OrderDetailID = ?',
        [OrderID, CourseID, Subtotal, orderDetailId],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { OrderDetailID: orderDetailId, ...orderDetailData });
        }
    );
};

// Xóa một chi tiết đơn hàng
exports.deleteOrderDetail = (orderDetailId, callback) => {
    db.query('DELETE FROM order_details WHERE OrderDetailID = ?', [orderDetailId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, { message: 'Chi tiết đơn hàng đã được xóa thành công' });
    });
};

// Lấy tẩt cả cac chi tiết đơn hàng theo OrderID
exports.getOrderDetailsByOrderId = (orderId, callback) => {
    db.query('SELECT * FROM order_details WHERE OrderID = ?', [orderId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results);
    });
};