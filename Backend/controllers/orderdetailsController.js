const orderDetailModel = require('../models/orderdetailsModel');

// Lấy tất cả các chi tiết đơn hàng
exports.getAllOrderDetails = (req, res) => {
    orderDetailModel.getAllOrderDetails((err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json(results);
    });
};

// Lấy chi tiết đơn hàng theo ID
exports.getOrderDetailById = (req, res) => {
    const { id } = req.params;
    orderDetailModel.getOrderDetailById(id, (err, result) => {
        if (err) {
            if (err.message === 'Chi tiết đơn hàng không tồn tại') {
                return res.status(404).json({ message: 'Chi tiết đơn hàng không tồn tại' });
            }
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json(result);
    });
};

// Tạo một chi tiết đơn hàng mới
exports.createOrderDetail = (req, res) => {
    const orderDetailData = req.body;
    orderDetailModel.createOrderDetail(orderDetailData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(201).json({ message: 'Tạo chi tiết đơn hàng thành công', data: result });
    });
};

// Cập nhật chi tiết đơn hàng
exports.updateOrderDetail = (req, res) => {
    const { id } = req.params;
    const orderDetailData = req.body;
    orderDetailModel.updateOrderDetail(id, orderDetailData, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json({ message: 'Cập nhật chi tiết đơn hàng thành công', data: result });
    });
};

// Xóa một chi tiết đơn hàng
exports.deleteOrderDetail = (req, res) => {
    const { id } = req.params;
    orderDetailModel.deleteOrderDetail(id, (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json({ message: 'Xóa chi tiết đơn hàng thành công', data: result });
    });
};

// Lay danh sách các khóa học trong chi tiết đơn hàng theo OrderID
exports.getOrderDetailsByOrderId = (req, res) => {
    const { id } = req.params;
    orderDetailModel.getOrderDetailsByOrderId(id, (err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Lỗi server', error: err });
        }
        res.status(200).json(results);
    });
};
