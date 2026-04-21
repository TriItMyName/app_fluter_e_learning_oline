const express = require('express');
const router = express.Router();
const lessonController = require('../controllers/lessonController');

// Routes cho lessons
router.get('/', lessonController.getAllLessons);
router.get('/:id', lessonController.getLessonById);
router.get('/course/:courseId', lessonController.getLessonsByCourseId);
router.get('/course/:courseId/first', lessonController.getFirstLessonByCourseId);
router.post('/', lessonController.createLesson);
router.put('/:id', lessonController.updateLesson);
router.delete('/:id', lessonController.deleteLesson);

module.exports = router;