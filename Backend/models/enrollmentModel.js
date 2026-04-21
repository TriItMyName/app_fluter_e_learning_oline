const db = require('../config/db');

// Lấy tất cả các enrollments
exports.getAllEnrollments = (callback) => {
    db.query('SELECT * FROM enrollment', (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results);
    });
};

// Lấy thông tin enrollment theo ID
exports.getEnrollmentById = (enrollmentId, callback) => {
    db.query('SELECT * FROM enrollment WHERE EnrollmentID = ?', [enrollmentId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        if (results.length === 0) {
            return callback(new Error('Enrollment không tồn tại'), null);
        }
        callback(null, results[0]);
    });
};

// Tạo một enrollment mới
exports.createEnrollment = (enrollmentData, callback) => {
    const { UserID, CourseID, CompletionStatus, SumPrice, CurrentLessonID } = enrollmentData;
    db.query(
        'INSERT INTO enrollment (UserID, CourseID, CompletionStatus, SumPrice, CurrentLessonID) VALUES (?, ?, ?, ?, ?)',
        [UserID, CourseID, CompletionStatus, SumPrice, CurrentLessonID],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { 
                EnrollmentID: results.insertId, 
                UserID, 
                CourseID, 
                CompletionStatus, 
                SumPrice, 
                CurrentLessonID 
            });
        }
    );
};

// Cập nhật thông tin enrollment
exports.updateEnrollment = (enrollmentId, enrollmentData, callback) => {
    const { UserID, CourseID, CompletionStatus, SumPrice, CurrentLessonID } = enrollmentData;
    db.query(
        'UPDATE enrollment SET UserID = ?, CourseID = ?, CompletionStatus = ?, SumPrice = ?, CurrentLessonID = ? WHERE EnrollmentID = ?',
        [UserID, CourseID, CompletionStatus, SumPrice, CurrentLessonID, enrollmentId],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { 
                EnrollmentID: enrollmentId, 
                UserID, 
                CourseID, 
                CompletionStatus, 
                SumPrice, 
                CurrentLessonID 
            });
        }
    );
};

// Xóa một enrollment
exports.deleteEnrollment = (enrollmentId, callback) => {
    db.query('DELETE FROM enrollment WHERE EnrollmentID = ?', [enrollmentId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, { message: 'Enrollment đã được xóa thành công' });
    });
};

// Lấy enrollments theo UserID
exports.getEnrollmentsByUserId = (userId, callback) => {
    const query = `
        SELECT e.*, c.CourseName, c.Description, c.Imag
        FROM enrollment e
        JOIN courses c ON e.CourseID = c.CourseID
        WHERE e.UserID = ?
        ORDER BY e.EnrollmentDate DESC
    `;
    db.query(query, [userId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results);
    });
};

// Kiểm tra xem user đã enroll course chưa
exports.checkEnrollment = (userId, courseId, callback) => {
    const query = 'SELECT * FROM enrollment WHERE UserID = ? AND CourseID = ?';
    db.query(query, [userId, courseId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results.length > 0 ? results[0] : null);
    });
};

// Cập nhật CurrentLessonID
exports.updateCurrentLesson = (enrollmentId, lessonId, callback) => {
    db.query(
        'UPDATE enrollment SET CurrentLessonID = ? WHERE EnrollmentID = ?',
        [lessonId, enrollmentId],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { EnrollmentID: enrollmentId, CurrentLessonID: lessonId });
        }
    );
};