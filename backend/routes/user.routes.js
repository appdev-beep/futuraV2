console.log("🔥 USER ROUTES LOADED");

const express = require('express');
const userController = require('../controllers/user.controller');
const { requireAuth, requireRole } = require('../middleware/auth.middleware');

const router = express.Router();

// 🔐 Require authentication for all routes
router.use(requireAuth);

// ✅ GET /api/users → MUST BE FIRST
router.get('/', userController.getAll);

// ✅ Public (limited) user info
router.get('/public/:id', userController.getPublicById);

// ✅ Change password (any authenticated user)
router.post('/change-password', userController.changePassword);

// 🔐 Role-based access (Admin, Supervisor, Manager, HR, AM)
router.use(requireRole('Admin', 'Supervisor', 'Manager', 'HR', 'AM'));

// ✅ Get employees under supervisor
router.get('/supervisor/employees', userController.getSupervisorEmployees);

// ✅ Create user
router.post('/', userController.create);

// ✅ Update user
router.put('/:id', userController.update);

// ✅ Delete user
router.delete('/:id', userController.deleteById);

// ❗ MUST BE LAST (dynamic route)
router.get('/:id', userController.getById);

module.exports = router;