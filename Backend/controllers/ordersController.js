const orderModel = require('../models/ordersModel');

// Lấy tất cả các đơn hàng
exports.getAllOrders = (req, res) => {
    orderModel.getAllOrders((err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json(results);
    });
};

// Lấy thông tin đơn hàng theo ID
exports.getOrderById = (req, res) => {
    const { id } = req.params;
    orderModel.getOrderById(id, (err, result) => {
        if (err) {
            if (err.message === 'Order không tồn tại') {
                return res.status(404).json({ message: 'Đơn hàng không tồn tại' });
            }
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json(result);
    });
};

// Tạo một đơn hàng mới
exports.createOrder = (req, res) => {
    const orderData = req.body;
    orderModel.createOrder(orderData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(201).json({ message: 'Tạo đơn hàng thành công', data: result });
    });
};

// Cập nhật thông tin đơn hàng
exports.updateOrder = (req, res) => {
    const { id } = req.params;
    const orderData = req.body;
    orderModel.updateOrder(id, orderData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json({ message: 'Cập nhật đơn hàng thành công', data: result });
    });
};

// Cập nhật trạng thái đơn hàng
exports.updateOrderStatus = (req, res) => {
    const { id } = req.params;
    const { status } = req.body;
    console.log('Dữ liệu nhận được từ body:', req.body); // Log dữ liệu nhận được từ client
    console.log('Đã gọi route /orders/:id/status với OrderID:', id, 'và trạng thái:', status);
    orderModel.updateOrderStatus(id, status, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json({ message: 'Cập nhật trạng thái đơn hàng thành công', data: result });
    });
};

// Xóa một đơn hàng
exports.deleteOrder = (req, res) => {
    const { id } = req.params;
    orderModel.deleteOrder(id, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json({ message: 'Xóa đơn hàng thành công', data: result });
    });
};

// Lọc đơn hàng theo tiêu chí
exports.filterOrders = (req, res) => {
    const filters = req.query;

    orderModel.filterOrders(filters, (err, results) => {
        if (err) {
            console.error('Lỗi khi lọc đơn hàng:', err);
            return res.status(500).json({ message: 'Lỗi máy chủ', error: err });
        }
        res.status(200).json(results);
    });
};

// Lấy tất cả các đơn hàng kèm tên người dùng
exports.getAllOrdersWithUserName = (req, res) => {
    orderModel.getAllOrdersWithUserName((err, results) => {
        if (err) {
            console.error('Lỗi khi lấy danh sách đơn hàng:', err); // Log lỗi
            return res.status(500).json({ message: 'Lỗi server', error: err.message || err });
        }
        if (!results || results.length === 0) {
            return res.status(404).json({ message: 'Không có đơn hàng nào' });
        }
        res.status(200).json(results); // Trả về danh sách đơn hàng kèm tên người dùng
    });
};

// Lấy thông tin đơn hàng kèm tên người dùng theo OrderID
exports.getOrderWithUserNameById = (req, res) => {
    const { id } = req.params; // Lấy OrderID từ URL

    orderModel.getOrderWithUserNameById(id, (err, result) => {
        if (err) {
            if (err.message === 'Order không tồn tại') {
                return res.status(404).json({ message: 'Đơn hàng không tồn tại' });
            }
            console.error('Lỗi khi lấy thông tin đơn hàng:', err); // Log lỗi
            return res.status(500).json({ message: 'Lỗi server', error: err.message || err });
        }
        res.status(200).json(result); // Trả về thông tin đơn hàng kèm tên người dùng
    });
};

//Lấy danh sách đơn hàng theo Status = 'Đã xử lý' theo UserID
exports.getProcessedOrders = (req, res) => {
    const { id } = req.params; // Lấy UserID từ URL

    orderModel.getProcessedOrders(id, (err, results) => {
        if (err) {
            console.error('Lỗi khi lấy danh sách đơn hàng:', err); // Log lỗi
            return res.status(500).json({ message: 'Lỗi server', error: err.message || err });
        }
        if (!results || results.length === 0) {
            console.log('Không tìm thấy đơn hàng với UserID:', id); // Log khi không tìm thấy
            return res.status(404).json({ message: `Không có đơn hàng nào với UserID ${id}` });
        }
        res.status(200).json(results); // Trả về danh sách đơn hàng đã xử lý theo UserID
    });
};