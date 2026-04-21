const db = require('../config/db');

// Lấy tiến trình học của một enrollment
exports.getProgressByEnrollmentId = (enrollmentId, callback) => {
    const query = `
        SELECT lp.*, l.LessonTitle, l.Duration, l.OrderIndex
        FROM lesson_progress lp
        JOIN lessons l ON lp.LessonID = l.LessonID
        WHERE lp.EnrollmentID = ?
        ORDER BY l.OrderIndex ASC
    `;
    db.query(query, [enrollmentId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results);
    });
};

// Lấy tiến trình học cụ thể của một lesson trong enrollment
exports.getProgressByEnrollmentAndLesson = (enrollmentId, lessonId, callback) => {
    const query = `
        SELECT * 
        FROM lesson_progress 
        WHERE EnrollmentID = ? AND LessonID = ?
    `;
    db.query(query, [enrollmentId, lessonId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results[0] || null);
    });
};

// Tạo hoặc cập nhật tiến trình học
exports.updateProgress = (progressData, callback) => {
    const { EnrollmentID, LessonID, WatchedPercentage, IsCompleted } = progressData;
    
    // Kiểm tra xem đã có tiến trình chưa
    const checkQuery = 'SELECT * FROM lesson_progress WHERE EnrollmentID = ? AND LessonID = ?';
    db.query(checkQuery, [EnrollmentID, LessonID], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        
        if (results.length > 0) {
            // Cập nhật tiến trình hiện có
            const updateQuery = `
                UPDATE lesson_progress 
                SET WatchedPercentage = ?, IsCompleted = ?, LastWatchedAt = CURRENT_TIMESTAMP
                WHERE EnrollmentID = ? AND LessonID = ?
            `;
            db.query(updateQuery, [WatchedPercentage, IsCompleted, EnrollmentID, LessonID], (err, updateResults) => {
                if (err) {
                    return callback(err, null);
                }
                callback(null, { 
                    ProgressID: results[0].ProgressID,
                    EnrollmentID, 
                    LessonID, 
                    WatchedPercentage, 
                    IsCompleted,
                    action: 'updated'
                });
            });
        } else {
            // Tạo tiến trình mới
            const insertQuery = `
                INSERT INTO lesson_progress (EnrollmentID, LessonID, WatchedPercentage, IsCompleted)
                VALUES (?, ?, ?, ?)
            `;
            db.query(insertQuery, [EnrollmentID, LessonID, WatchedPercentage, IsCompleted], (err, insertResults) => {
                if (err) {
                    return callback(err, null);
                }
                callback(null, { 
                    ProgressID: insertResults.insertId,
                    EnrollmentID, 
                    LessonID, 
                    WatchedPercentage, 
                    IsCompleted,
                    action: 'created'
                });
            });
        }
    });
};

// Đánh dấu lesson hoàn thành
exports.markLessonCompleted = (enrollmentId, lessonId, callback) => {
    this.updateProgress({
        EnrollmentID: enrollmentId,
        LessonID: lessonId,
        WatchedPercentage: 100.00,
        IsCompleted: true
    }, callback);
};

// Lấy thống kê tiến trình học của một enrollment
exports.getProgressStats = (enrollmentId, callback) => {
    const query = `
        SELECT 
            COUNT(*) as TotalLessons,
            SUM(CASE WHEN lp.IsCompleted = 1 THEN 1 ELSE 0 END) as CompletedLessons,
            AVG(lp.WatchedPercentage) as AverageProgress
        FROM lessons l
        JOIN courses c ON l.CourseID = c.CourseID
        JOIN enrollment e ON c.CourseID = e.CourseID
        LEFT JOIN lesson_progress lp ON l.LessonID = lp.LessonID AND lp.EnrollmentID = e.EnrollmentID
        WHERE e.EnrollmentID = ?
    `;
    db.query(query, [enrollmentId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, results[0]);
    });
};

// Xóa tiến trình học
exports.deleteProgress = (enrollmentId, lessonId, callback) => {
    db.query(
        'DELETE FROM lesson_progress WHERE EnrollmentID = ? AND LessonID = ?', 
        [enrollmentId, lessonId], 
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { message: 'Tiến trình học đã được xóa thành công' });
        }
    );
};