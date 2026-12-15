// src/middleware/auth.middleware.js
const jwt = require('jsonwebtoken');
const { db } = require('../config/db');

// Fetch all role NAMES for a user via user_roles -> roles, falling back to the
// primary `role` column when no rows exist (pre-migration users).
async function getRolesForUser(userId, primaryRole = null) {
  try {
    const [rows] = await db.query(
      `SELECT r.name AS role
         FROM user_roles ur
         JOIN roles r ON r.id = ur.role_id
        WHERE ur.user_id = ?`,
      [userId]
    );
    let roles = rows.map((r) => r.role);
    if (roles.length === 0 && primaryRole) roles = [primaryRole];
    if (primaryRole && !roles.includes(primaryRole)) roles.push(primaryRole);
    return roles;
  } catch (err) {
    console.error('Error fetching user roles:', err);
    return primaryRole ? [primaryRole] : [];
  }
}

// Read JWT and attach req.user
function requireAuth(req, res, next) {
  try {
    const authHeader = req.headers.authorization || '';
    const [scheme, token] = authHeader.split(' ');
    if (!token || scheme !== 'Bearer') {
      return res.status(401).json({ message: 'Authentication required' });
    }
    let decoded;
    try {
      decoded = jwt.verify(token, process.env.JWT_SECRET);
    } catch (e) {
      return res.status(401).json({ message: 'Invalid or expired token' });
    }
    if (!decoded || !decoded.id) {
      return res.status(401).json({ message: 'Invalid token payload' });
    }
    req.user = decoded;
    next();
  } catch (err) {
    console.error('Auth error:', err.message);
    return res.status(401).json({ message: 'Invalid or expired token' });
  }
}

// Basic role-based guard
function requireRole(...allowedRoles) {
  const roles = allowedRoles.filter(Boolean); // remove undefined/null if any

  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ message: 'Authentication required' });
    }
    // If no specific roles passed, just require authenticated
    if (roles.length === 0) {
      return next();
    }
    // Support multiple roles per user: allow if ANY of the user's roles match.
    const userRoles = Array.isArray(req.user.roles) && req.user.roles.length
      ? req.user.roles
      : [req.user.role];
    const allowed = userRoles.some((r) => roles.includes(r));
    if (!allowed) {
      return res.status(403).json({
        message: 'Forbidden: insufficient role',
        requiredRoles: roles,
        yourRoles: userRoles,
      });
    }
    next();
  };
}

// Check if user can approve CL for specific employee
async function canApproveCLForEmployee(userId, employeeId) {
  try {
    const [empRows] = await db.query(
      `SELECT manager_id, am_id, supervisor_id, department_id FROM users WHERE id = ?`,
      [employeeId]
    );
    
    if (!empRows.length) return false;
    
    const emp = empRows[0];
    const [userRows] = await db.query(
      `SELECT role, department_id FROM users WHERE id = ?`,
      [userId]
    );

    if (!userRows.length) return false;

    const user = userRows[0];
    const userRoles = await getRolesForUser(userId, user.role);

    // Individual assignments take priority
    if (emp.manager_id === userId || emp.am_id === userId || emp.supervisor_id === userId) {
      return true;
    }

    // Fallback to department-based roles (any matching role qualifies)
    if (user.department_id === emp.department_id) {
      return ['Manager', 'AM', 'Supervisor', 'HR'].some((r) => userRoles.includes(r));
    }

    // HR can approve any CL
    return userRoles.includes('HR');
  } catch (err) {
    console.error('Error checking CL approval permission:', err);
    return false;
  }
}

// Check if user can approve IDP for specific employee
async function canApproveIDPForEmployee(userId, employeeId) {
  try {
    const [empRows] = await db.query(
      `SELECT manager_id, am_id, supervisor_id, department_id FROM users WHERE id = ?`,
      [employeeId]
    );
    
    if (!empRows.length) return false;
    
    const emp = empRows[0];
    const [userRows] = await db.query(
      `SELECT role, department_id FROM users WHERE id = ?`,
      [userId]
    );
    
    if (!userRows.length) return false;
    
    const user = userRows[0];
    const userRoles = await getRolesForUser(userId, user.role);

    // Individual assignments take priority
    if (emp.manager_id === userId || emp.am_id === userId || emp.supervisor_id === userId) {
      return true;
    }

    // Fallback to department-based roles (any matching role qualifies)
    if (user.department_id === emp.department_id) {
      return ['Manager', 'AM', 'Supervisor', 'HR'].some((r) => userRoles.includes(r));
    }

    // HR can approve any IDP
    return userRoles.includes('HR');
  } catch (err) {
    console.error('Error checking IDP approval permission:', err);
    return false;
  }
}

// Middleware for CL approval authorization
function requireCLApprovalPermission(req, res, next) {
  return async (req, res, next) => {
    try {
      const clId = req.params.id;
      
      // Get employee ID from CL
      const [clRows] = await db.query(
        `SELECT employee_id FROM cl_headers WHERE id = ?`,
        [clId]
      );
      
      if (!clRows.length) {
        return res.status(404).json({ message: 'CL not found' });
      }
      
      const employeeId = clRows[0].employee_id;
      const canApprove = await canApproveCLForEmployee(req.user.id, employeeId);
      
      if (!canApprove) {
        return res.status(403).json({ 
          message: 'You do not have permission to approve this CL' 
        });
      }
      
      next();
    } catch (err) {
      console.error('CL approval permission check failed:', err);
      return res.status(500).json({ message: 'Permission check failed' });
    }
  };
}

// Middleware for IDP approval authorization
function requireIDPApprovalPermission(req, res, next) {
  return async (req, res, next) => {
    try {
      const idpId = req.params.id;
      
      // Get employee ID from IDP
      const [idpRows] = await db.query(
        `SELECT employee_id FROM idp_headers WHERE id = ?`,
        [idpId]
      );
      
      if (!idpRows.length) {
        return res.status(404).json({ message: 'IDP not found' });
      }
      
      const employeeId = idpRows[0].employee_id;
      const canApprove = await canApproveIDPForEmployee(req.user.id, employeeId);
      
      if (!canApprove) {
        return res.status(403).json({ 
          message: 'You do not have permission to approve this IDP' 
        });
      }
      
      next();
    } catch (err) {
      console.error('IDP approval permission check failed:', err);
      return res.status(500).json({ message: 'Permission check failed' });
    }
  };
}

// Can this user open a CL or IDP record? `header` is the raw cl_headers / idp_headers row.
// HR and Admin see everything; otherwise the employee, anyone named on the record, and
// anyone the approval rules let act for that employee (canApproveFn) may view it.
async function canViewRecord(user, header, canApproveFn) {
  if (!user || !header) return false;
  const roles = Array.isArray(user.roles) && user.roles.length ? user.roles : [user.role];
  if (roles.includes('HR') || roles.includes('Admin')) return true;

  const uid = Number(user.id);
  const named = [header.employee_id, header.supervisor_id, header.manager_id, header.am_id];
  if (named.some((v) => v != null && Number(v) === uid)) return true;

  return canApproveFn(uid, Number(header.employee_id));
}

// Allow access if requesting own resource (req.params.id) or if user has one of the allowed roles
function allowSelfOrRole(...allowedRoles) {
  const roles = allowedRoles.filter(Boolean);
  return (req, res, next) => {
    if (!req.user) return res.status(401).json({ message: 'Authentication required' });

    const targetId = req.params.id || req.params.employeeId || req.params.userId;
    if (targetId && String(req.user.id) === String(targetId)) {
      return next();
    }

    if (roles.length === 0) return next();

    const userRoles = Array.isArray(req.user.roles) && req.user.roles.length
      ? req.user.roles
      : [req.user.role];
    if (userRoles.some((r) => roles.includes(r))) return next();

    return res.status(403).json({ message: 'Forbidden: insufficient role' });
  };
}

module.exports = { 
  requireAuth, 
  requireRole, 
  allowSelfOrRole,
  canApproveCLForEmployee,
  canApproveIDPForEmployee,
  canViewRecord,
  requireCLApprovalPermission,
  requireIDPApprovalPermission
};

