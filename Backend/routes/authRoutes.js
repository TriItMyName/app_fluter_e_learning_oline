const express = require('express');
const db = require('../config/db'); // Kết nối MySQL
const bcrypt = require('bcryptjs'); // Nếu bạn sử dụng mã hóa mật khẩu
const router = express.Router();

router.post('/users/checklogin', (req, res) => {
    const { Email, Password } = req.body;

    if (!Email || !Password) {
        return res.status(400).json({ message: 'Email và mật khẩu là bắt buộc.' });
    }

    // Truy vấn cơ sở dữ liệu để tìm user và vai trò
    const query = `
        SELECT u.*, r.RoleName 
        FROM users u
        JOIN userrole ur ON u.UserID = ur.UserID
        JOIN roles r ON ur.RoleID = r.RoleID
        WHERE u.Email = ?;
    `;
    db.query(query, [Email], async (err, results) => {
        if (err) {
            console.error('Lỗi khi truy vấn database:', err);
            return res.status(500).json({ message: 'Đã xảy ra lỗi trên server.' });
        }

        if (results.length === 0) {
            return res.status(404).json({ message: 'Email hoặc mật khẩu không đúng.' });
        }

        const user = results[0];

        // Nếu mật khẩu được mã hóa, kiểm tra bằng bcrypt
        const isPasswordValid = await bcrypt.compare(Password, user.Password);
        if (!isPasswordValid) {
            return res.status(401).json({ message: 'Email hoặc mật khẩu không đúng.' });
        }

        // Kiểm tra vai trò của người dùng
        if (user.RoleName === 'Admin') {
            // Truy cập trang quản trị
            return res.status(200).json({ 
                message: 'Đăng nhập thành công!', 
                user: { id: user.UserID, email: user.Email, username: user.UserName, role: user.RoleName, access: 'admin' } 
            });
        } else if (user.RoleName === 'Student') {
            // Truy cập trang dành cho học viên
            return res.status(200).json({ 
                message: 'Đăng nhập thành công!', 
                user: { id: user.UserID, email: user.Email, username: user.UserName, role: user.RoleName, access: 'student' } 
            });
        } else {
            // Vai trò không được phép truy cập
            return res.status(403).json({ message: 'Bạn không có quyền truy cập.' });
        }
    });
});

router.get('/users/non-admins/count', (req, res) => {
    const query = `
        SELECT COUNT(*) AS NonAdminCount
        FROM users u
        JOIN userrole ur ON u.UserID = ur.UserID
        JOIN roles r ON ur.RoleID = r.RoleID
        WHERE r.RoleName != 'Admin';
    `;

    db.query(query, (err, results) => {
        if (err) {
            console.error('Lỗi khi truy vấn database:', err);
            return res.status(500).json({ message: 'Đã xảy ra lỗi trên server.' });
        }

        const count = results[0]?.NonAdminCount || 0;
        return res.status(200).json({ 
            message: 'Số lượng user không có quyền admin.', 
            count 
        });
    });
});




module.exports = router;