const db = require('../config/db');
const os = require('os');

// Function để lấy IP server
function getServerIP() {
    const interfaces = os.networkInterfaces();
    for (const interfaceName in interfaces) {
        const interfaceInfo = interfaces[interfaceName];
        for (const alias of interfaceInfo) {
            if (alias.family === 'IPv4' && !alias.internal && alias.address !== '127.0.0.1') {
                return alias.address;
            }
        }
    }
    return 'localhost';
}

// Function để tạo đầy đủ video URL cho Android
function buildVideoURL(videoPath) {
    const serverIP = getServerIP();
    const port = process.env.PORT || 3000;
    
    // Nếu videoPath đã là URL đầy đủ, extract tên file
    if (videoPath.startsWith('http://') || videoPath.startsWith('https://')) {
        const fileName = videoPath.split('/').pop();
        return `http://${serverIP}:${port}/videos/${fileName}`;
    }
    
    // Nếu chỉ là tên file thì tạo URL đầy đủ
    // Files sẽ được tìm trong src/assets/videos/
    return `http://${serverIP}:${port}/videos/${videoPath}`;
}

// Function để tạo đầy đủ image URL cho Android
function buildImageURL(imagePath) {
    const serverIP = getServerIP();
    const port = process.env.PORT || 3000;
    
    // Xử lý đường dẫn image hiện tại từ FontEnd
    if (imagePath && imagePath.includes('src/assets/img/')) {
        const fileName = imagePath.split('/').pop();
        return `http://${serverIP}:${port}/images/${fileName}`;
    }
    
    return imagePath; // Trả về nguyên nếu không cần xử lý
}

// Lấy tất cả các lessons
exports.getAllLessons = (callback) => {
    db.query('SELECT * FROM lessons ORDER BY OrderIndex ASC', (err, results) => {
        if (err) {
            return callback(err, null);
        }
        
        // Cập nhật VideoURL để tương thích với Android
        const updatedResults = results.map(lesson => ({
            ...lesson,
            VideoURL: buildVideoURL(lesson.VideoURL)
        }));
        
        callback(null, updatedResults);
    });
};

// Lấy thông tin lesson theo ID
exports.getLessonById = (lessonId, callback) => {
    db.query('SELECT * FROM lessons WHERE LessonID = ?', [lessonId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        if (results.length === 0) {
            return callback(new Error('Lesson không tồn tại'), null);
        }
        
        // Cập nhật VideoURL để tương thích với Android
        const lesson = results[0];
        lesson.VideoURL = buildVideoURL(lesson.VideoURL);
        
        callback(null, lesson);
    });
};

// Lấy các lessons theo CourseID
exports.getLessonsByCourseId = (courseId, callback) => {
    const query = `
        SELECT * 
        FROM lessons 
        WHERE CourseID = ?
        ORDER BY OrderIndex ASC
    `;
    db.query(query, [courseId], (err, results) => {
        if (err) {
            console.error('Lỗi truy vấn SQL:', err);
            return callback(err, null);
        }
        
        // Cập nhật VideoURL để tương thích với Android
        const updatedResults = results.map(lesson => ({
            ...lesson,
            VideoURL: buildVideoURL(lesson.VideoURL)
        }));
        
        callback(null, updatedResults);
    });
};

// Tạo một lesson mới
exports.createLesson = (lessonData, callback) => {
    const { CourseID, LessonTitle, VideoURL, Duration, OrderIndex } = lessonData;
    db.query(
        'INSERT INTO lessons (CourseID, LessonTitle, VideoURL, Duration, OrderIndex) VALUES (?, ?, ?, ?, ?)',
        [CourseID, LessonTitle, VideoURL, Duration, OrderIndex || 1],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { 
                LessonID: results.insertId, 
                CourseID, 
                LessonTitle, 
                VideoURL, 
                Duration, 
                OrderIndex: OrderIndex || 1 
            });
        }
    );
};

// Cập nhật thông tin lesson
exports.updateLesson = (lessonId, lessonData, callback) => {
    const { CourseID, LessonTitle, VideoURL, Duration, OrderIndex } = lessonData;

    db.query(
        'UPDATE lessons SET CourseID = ?, LessonTitle = ?, VideoURL = ?, Duration = ?, OrderIndex = ? WHERE LessonID = ?',
        [CourseID, LessonTitle, VideoURL, Duration, OrderIndex, lessonId],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { 
                LessonID: lessonId, 
                CourseID, 
                LessonTitle, 
                VideoURL, 
                Duration, 
                OrderIndex 
            });
        }
    );
};

// Xóa một lesson
exports.deleteLesson = (lessonId, callback) => {
    db.query('DELETE FROM lessons WHERE LessonID = ?', [lessonId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, { message: 'Lesson đã được xóa thành công' });
    });
};

// Lấy lesson đầu tiên của một course
exports.getFirstLessonByCourseId = (courseId, callback) => {
    const query = `
        SELECT * 
        FROM lessons 
        WHERE CourseID = ?
        ORDER BY OrderIndex ASC
        LIMIT 1
    `;
    db.query(query, [courseId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        if (results.length === 0) {
            return callback(new Error('Không có lesson nào trong course này'), null);
        }
        
        // Cập nhật VideoURL để tương thích với Android
        const lesson = results[0];
        lesson.VideoURL = buildVideoURL(lesson.VideoURL);
        
        callback(null, lesson);
    });
};