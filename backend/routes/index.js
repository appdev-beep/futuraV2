// backend/routes/index.js

const express = require('express');
const router = express.Router();

// ✅ Import all route modules
const authRoutes = require('./auth.routes');
const userRoutes = require('./user.routes');
const lookupRoutes = require('./lookup.routes');
const notificationsRoutes = require('./notifications.routes');
const recentActionsRoutes = require('./recentActions.routes');
const clRoutes = require('./cl.routes');
const idpRoutes = require('./idp.routes');
const idpUploadRoutes = require('./idp.upload.routes');

// 🔥 Debug log (keep this for now)
console.log("🔥 ROUTES INDEX LOADED");

// ✅ Mount routes (NO /api here — handled in server.js)
router.use('/auth', authRoutes);
router.use('/users', userRoutes);
router.use('/lookup', lookupRoutes);
router.use('/notifications', notificationsRoutes);
router.use('/recent-actions', recentActionsRoutes);
router.use('/cl', clRoutes);
router.use('/idp', idpRoutes);
router.use('/idp', idpUploadRoutes);

// ✅ Export router
module.exports = router;