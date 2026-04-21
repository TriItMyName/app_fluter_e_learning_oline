const db = require('../config/db');

// Lấy tất cả các đơn hàng
exports.getAllOrders = (callback) => {
    db.query('SELECT * FROM orders', (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results);
    });
};

// Lấy tất cả các đơn hàng kèm tên người dùng
exports.getAllOrdersWithUserName = (callback) => {
    const query = `
        SELECT o.*, u.UserName 
        FROM orders o
        JOIN users u ON o.UserID = u.UserID
    `;
    db.query(query, (err, results) => {
        if (err) {
            console.error('Lỗi truy vấn SQL:', err); // Log lỗi SQL
            return callback(err, null);
        }
        callback(null, results); // Trả về danh sách đơn hàng kèm tên người dùng
    });
};

// Lấy thông tin đơn hàng theo ID
exports.getOrderById = (orderId, callback) => {
    db.query('SELECT * FROM orders WHERE OrderID = ?', [orderId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        if (results.length === 0) {
            return callback(new Error('Order không tồn tại'), null);
        }
        callback(null, results[0]);
    });
};

// Lấy thông tin đơn hàng kèm tên người dùng theo OrderID
exports.getOrderWithUserNameById = (orderId, callback) => {
    const query = `
        SELECT o.*, u.UserName 
        FROM orders o
        JOIN users u ON o.UserID = u.UserID
        WHERE o.OrderID = ?
    `;
    db.query(query, [orderId], (err, results) => {
        if (err) {
            console.error('Lỗi truy vấn SQL:', err); // Log lỗi SQL
            return callback(err, null);
        }
        if (results.length === 0) {
            return callback(new Error('Order không tồn tại'), null);
        }
        callback(null, results[0]); // Trả về thông tin đơn hàng đầu tiên
    });
};

// Tạo một đơn hàng mới
exports.createOrder = (orderData, callback) => {
    const { UserID, TotalAmount, Status = 'Chưa xử lý', Notes } = orderData;
    db.query(
        'INSERT INTO orders (UserID, OrderDate, TotalAmount, Status, Notes) VALUES (?, CURRENT_TIMESTAMP, ?, ?, ?)',
        [UserID, TotalAmount, Status, Notes],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { OrderID: results.insertId, ...orderData });
        }
    );
};

// Cập nhật thông tin đơn hàng
exports.updateOrder = (orderId, orderData, callback) => {
    const { UserID, TotalAmount, Status, Notes } = orderData;
    db.query(
        'UPDATE orders SET UserID = ?, TotalAmount = ?, Status = ?, Notes = ? WHERE OrderID = ?',
        [UserID, TotalAmount, Status, Notes, orderId],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { OrderID: orderId, ...orderData });
        }
    );
};

// Câp nhật trạng thái đơn hàng
exports.updateOrderStatus = (orderId, status, callback) => {
    db.query('UPDATE orders SET Status = ? WHERE OrderID = ?', [status, orderId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, { message: 'Trạng thái đơn hàng đã được cập nhật' });
    });
};

// Xóa một đơn hàng
exports.deleteOrder = (orderId, callback) => {
    db.query('DELETE FROM orders WHERE OrderID = ?', [orderId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, { message: 'Order đã được xóa thành công' });
    });
};

//Lấy danh sách đơn hàng theo Status = 'Đã xử lý' theo UserID
exports.getProcessedOrders = (userId, callback) => {
    const query = 'SELECT * FROM orders WHERE Status = "Đã xử lý" AND UserID = ?';
    console.log('Đang thực hiện truy vấn SQL:', query, 'với UserID:', userId); // Log truy vấn và UserID
    db.query(query, [userId], (err, results) => {
        if (err) {
            console.error('Lỗi truy vấn SQL:', err); // Log lỗi SQL
            return callback(err, null);
        }
        if (results.length === 0) {
            console.log('Không tìm thấy đơn hàng với UserID:', userId); // Log khi không tìm thấy
        }
        callback(null, results);
    });
};

// Lọc đơn hàng theo các tiêu chí
exports.filterOrders = (filters, callback) => {
    const { status, keyword, timeStart, timeEnd } = filters;

    let query = 'SELECT * FROM orders WHERE 1=1';
    const params = [];

    // Lọc theo trạng thái
    if (status) {
        query += ' AND Status = ?';
        params.push(status);
    }

    // Lọc theo từ khóa
    if (keyword) {
        query += ' AND (UserID LIKE ? OR Notes LIKE ?)';
        params.push(`%${keyword}%`, `%${keyword}%`);
    }

    // Lọc theo thời gian
    if (timeStart) {
        query += ' AND OrderDate >= ?';
        params.push(timeStart);
    }
    if (timeEnd) {
        query += ' AND OrderDate <= ?';
        params.push(timeEnd);
    }

    db.query(query, params, (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results);
    });
};