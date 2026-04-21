const express = require('express');
const router = express.Router();
const lessonProgressController = require('../controllers/lesson_progressController');

// Routes cho lesson progress
router.get('/enrollment/:enrollmentId', lessonProgressController.getProgressByEnrollmentId);
router.get('/enrollment/:enrollmentId/lesson/:lessonId', lessonProgressController.getProgressByEnrollmentAndLesson);
router.get('/enrollment/:enrollmentId/stats', lessonProgressController.getProgressStats);
router.post('/update', lessonProgressController.updateProgress);
router.put('/enrollment/:enrollmentId/lesson/:lessonId/complete', lessonProgressController.markLessonCompleted);
router.delete('/enrollment/:enrollmentId/lesson/:lessonId', lessonProgressController.deleteProgress);

module.exports = router;