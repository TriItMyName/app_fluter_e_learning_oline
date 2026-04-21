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

// Function để tạo đầy đủ image URL cho Android
function buildImageURL(imagePath) {
    const serverIP = getServerIP();
    const port = process.env.PORT || 3000;
    
    if (imagePath && imagePath.includes('src/assets/img/')) {
        const fileName = imagePath.split('/').pop();
        // Tất cả ảnh đều từ /images/ (không còn products/)
        return `http://${serverIP}:${port}/images/${fileName}`;
    }
    
    return imagePath;
}

// Lấy tất cả các courses
exports.getAllCourses = (callback) => {
    db.query('SELECT * FROM courses', (err, results) => {
        if (err) {
            return callback(err, null);
        }
        
        // Cập nhật Image URLs để tương thích với Android
        const updatedResults = results.map(course => ({
            ...course,
            Imag: buildImageURL(course.Imag)
        }));
        
        callback(null, updatedResults);
    });
};

// Lấy thông tin course theo ID
exports.getCourseById = (courseId, callback) => {
    db.query('SELECT * FROM courses WHERE CourseID = ?', [courseId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        if (results.length === 0) {
            return callback(new Error('Course không tồn tại'), null);
        }
        
        // Cập nhật Image URL để tương thích với Android
        const course = results[0];
        course.Imag = buildImageURL(course.Imag);
        
        callback(null, course);
    });
};


// Lấy các khóa học theo CategoryID
exports.getCoursesByCategoryId = (categoryId, callback) => {
    const query = `
        SELECT * 
        FROM courses 
        WHERE CategoryID = ?
    `;
    db.query(query, [categoryId], (err, results) => {
        if (err) {
            console.error('Lỗi truy vấn SQL:', err); // Log lỗi SQL
            return callback(err, null);
        }
        if (results.length === 0) {
            return callback(null, []); // Trả về mảng rỗng thay vì lỗi
        }
        callback(null, results); // Trả về danh sách các khóa học
    });
};

// Tạo một course mới
exports.createCourse = (courseData, callback) => {
    const { CourseName, Description, CategoryID, Price, Imag } = courseData;
    db.query(
        'INSERT INTO courses (CourseName, Description, CategoryID, Price, Imag) VALUES (?, ?, ?, ?, ?)',
        [CourseName, Description, CategoryID, Price, Imag],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { CourseID: results.insertId, CourseName, Description, CategoryID, Price, Imag });
        }
    );
};

// Cập nhật thông tin course
exports.updateCourse = (courseId, courseData, callback) => {
    const { CourseName, Description, CategoryID, Price, Imag } = courseData;

    db.query(
        'UPDATE courses SET CourseName = ?, Description = ?, CategoryID = ?, Price = ?, Imag = ? WHERE CourseID = ?',
        [CourseName, Description, CategoryID, Price, Imag, courseId],
        (err, results) => {
            if (err) {
                return callback(err, null);
            }
            callback(null, { CourseID: courseId, CourseName, Description, CategoryID, Price, Imag });
        }
    );
};

// Xóa một course
exports.deleteCourse = (courseId, callback) => {
    db.query('DELETE FROM courses WHERE CourseID = ?', [courseId], (err, results) => {
        if (err) {
            return callback(err, null);
        }
        callback(null, { message: 'Course đã được xóa thành công' });
    });
};