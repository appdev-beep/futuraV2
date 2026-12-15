const { db } = require('../config/db');
const bcrypt = require('bcryptjs');

const ALLOWED_ROLES = ['Employee', 'Supervisor', 'AM', 'Manager', 'HR', 'Admin'];

// Highest-privilege first. Used to pick the "primary" role (users.role column)
// that drives the default landing dashboard.
const ROLE_PRIORITY = ['Admin', 'HR', 'Manager', 'AM', 'Supervisor', 'Employee'];

// Normalize an incoming role / roles input into a clean, validated array.
function normalizeRoles(roles, fallbackRole) {
  let list = Array.isArray(roles) ? roles.slice() : roles ? [roles] : [];
  if (list.length === 0 && fallbackRole) list = [fallbackRole];
  list = [...new Set(list)].filter((r) => ALLOWED_ROLES.includes(r));
  return list;
}

// Pick the highest-privilege role as the primary role.
function pickPrimaryRole(roles) {
  for (const r of ROLE_PRIORITY) {
    if (roles.includes(r)) return r;
  }
  return roles[0] || null;
}

// Replace a user's roles in the user_roles junction table.
// `roles` is an array of role NAMES; we map them to roles.id before inserting.
async function syncUserRoles(conn, userId, roles) {
  const runner = conn || db;
  await runner.query('DELETE FROM user_roles WHERE user_id = ?', [userId]);
  if (roles.length) {
    const [roleRows] = await runner.query(
      'SELECT id, name FROM roles WHERE name IN (?)',
      [roles]
    );
    const idByName = {};
    roleRows.forEach((r) => { idByName[r.name] = r.id; });
    const valid = roles.filter((n) => idByName[n] != null);
    if (valid.length) {
      const placeholders = valid.map(() => '(?, ?)').join(', ');
      const params = [];
      valid.forEach((n) => params.push(userId, idByName[n]));
      await runner.query(
        `INSERT INTO user_roles (user_id, role_id) VALUES ${placeholders}`,
        params
      );
    }
  }
}

// Fetch a user's role NAMES (for read endpoints) via user_roles -> roles.
async function fetchUserRoles(userId, primaryRole = null) {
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
}

async function createUser({
  employee_id,
  name,
  email,
  position_id,
  department_id,
  role,
  roles,
  password,
  supervisor_id,
  manager_id,
  am_id,
  review_period_id
}) {
  // Accept either a single `role` or a `roles` array. Normalize + validate.
  const roleList = normalizeRoles(roles, role);
  if (roleList.length === 0) {
    const err = new Error('At least one valid role is required');
    err.statusCode = 400;
    throw err;
  }
  // Primary role stored on users.role for backward compatibility.
  role = pickPrimaryRole(roleList);

  // Check if user with this email already exists
  const [existingUsers] = await db.query(
    'SELECT id, is_active FROM users WHERE email = ?',
    [email]
  );

  if (existingUsers.length > 0) {
    const existingUser = existingUsers[0];
    
    if (existingUser.is_active === 1) {
      const err = new Error('A user with this email already exists');
      err.statusCode = 400;
      throw err;
    } else {
      // User exists but is inactive - reactivate them
      const passwordHash = await bcrypt.hash(password, 10);
      
      await db.query(
        `
        UPDATE users
        SET employee_id = ?, name = ?, position_id = ?, department_id = ?, 
            role = ?, password = ?, supervisor_id = ?, manager_id = ?, am_id = ?, review_period_id = ?,
            is_active = 1, updated_at = NOW()
        WHERE id = ?
        `,
        [employee_id, name, position_id, department_id, role, passwordHash, supervisor_id || null, manager_id || null, am_id || null, review_period_id || null, existingUser.id]
      );

      const userId = existingUser.id;

      // Sync the multi-role assignments.
      await syncUserRoles(null, userId, roleList);

      // Return updated user with department_name and position_title
      const [rows] = await db.query(
        `
        SELECT
          u.id,
          u.employee_id,
          u.name,
          u.email,
          u.position_id,
          u.department_id,
          u.role,
          u.is_active,
          d.name  AS department_name,
          p.title AS position_title,
          u.created_at,
          u.updated_at
        FROM users u
        LEFT JOIN departments d ON u.department_id = d.id
        LEFT JOIN positions   p ON u.position_id = p.id
        WHERE u.id = ?
        `,
        [userId]
      );

      const reactivated = rows[0];
      if (reactivated) reactivated.roles = roleList;
      return reactivated;
    }
  }

  // Create new user
  const passwordHash = await bcrypt.hash(password, 10);

  const [result] = await db.query(
    `
    INSERT INTO users
      (employee_id, name, email, position_id, department_id, role, password, supervisor_id, manager_id, am_id, review_period_id, is_active, created_at, updated_at)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, NOW(), NOW())
    `,
    [employee_id, name, email, position_id, department_id, role, passwordHash, supervisor_id || null, manager_id || null, am_id || null, review_period_id || null]
  );

  const userId = result.insertId;

  // Persist the multi-role assignments.
  await syncUserRoles(null, userId, roleList);

  // Return user with department_name and position_title for consistency
  const [rows] = await db.query(
    `
    SELECT
      u.id,
      u.employee_id,
      u.name,
      u.email,
      u.position_id,
      u.department_id,
      u.role,
      u.is_active,
      u.review_period_id,
      d.name  AS department_name,
      p.title AS position_title,
      rp.name AS review_period_name,
      u.created_at,
      u.updated_at
    FROM users u
    LEFT JOIN departments d ON u.department_id = d.id
    LEFT JOIN positions   p ON u.position_id = p.id
    LEFT JOIN cycles rp ON u.review_period_id = rp.id
    WHERE u.id = ?
    `,
    [userId]
  );

  const created = rows[0];
  if (created) created.roles = roleList;
  return created;
}

async function listUsers() {
  const [rows] = await db.query(
    `
    SELECT
      u.id,
      u.employee_id,
      u.name,
      u.email,
      u.position_id,
      u.department_id,
      u.role,
      u.is_active,
      u.supervisor_id,
      u.review_period_id,
      u.manager_id,
      u.am_id,
      rp.name AS review_period_name,
      d.name  AS department_name,
      p.title AS position_title,
      s.name  AS supervisor_name,
      m.name  AS manager_name,
      am.name AS am_name,
      u.created_at,
      u.updated_at
    FROM users u
    LEFT JOIN departments d ON u.department_id = d.id
    LEFT JOIN positions   p ON u.position_id = p.id
    LEFT JOIN users       s ON u.supervisor_id = s.id
    LEFT JOIN users       m ON u.manager_id = m.id
    LEFT JOIN users       am ON u.am_id = am.id
    LEFT JOIN cycles rp ON u.review_period_id = rp.id
    WHERE u.is_active = 1
    ORDER BY u.created_at DESC
    `
  );

  // Attach the roles array to each user in a single extra query.
  if (rows.length) {
    const ids = rows.map((r) => r.id);
    const [roleRows] = await db.query(
      `SELECT ur.user_id, r.name AS role
         FROM user_roles ur
         JOIN roles r ON r.id = ur.role_id
        WHERE ur.user_id IN (?)`,
      [ids]
    );
    const byUser = {};
    for (const rr of roleRows) {
      (byUser[rr.user_id] = byUser[rr.user_id] || []).push(rr.role);
    }
    for (const u of rows) {
      const list = byUser[u.id] || (u.role ? [u.role] : []);
      if (u.role && !list.includes(u.role)) list.push(u.role);
      u.roles = list;
    }
  }

  return rows;
}

async function getUserById(userId) {
  // Fetch user with department, position, supervisor, manager, and AM names
  const [rows] = await db.query(
    `
    SELECT
      u.id,
      u.employee_id,
      u.name,
      u.email,
      u.position_id,
      u.department_id,
      u.role,
      u.is_active,
      u.supervisor_id,
      u.review_period_id,
      u.manager_id,
      u.am_id,
      rp.name AS review_period_name,
      d.name  AS department_name,
      p.title AS position_title,
      s.name  AS supervisor_name,
      m.name  AS manager_name,
      am.name AS am_name,
      u.created_at,
      u.updated_at
    FROM users u
    LEFT JOIN departments d ON u.department_id = d.id
    LEFT JOIN positions   p ON u.position_id = p.id
    LEFT JOIN users       s ON u.supervisor_id = s.id
    LEFT JOIN users       m ON u.manager_id = m.id
    LEFT JOIN users       am ON u.am_id = am.id
    LEFT JOIN cycles rp ON u.review_period_id = rp.id
    WHERE u.id = ?
    `,
    [userId]
  );

  if (!rows || rows.length === 0) return null;

  const found = rows[0];
  found.roles = await fetchUserRoles(found.id, found.role);
  return found;
}

async function deleteUser(userId) {
  const connection = await db.getConnection();
  
  try {
    await connection.beginTransaction();

    // Clean up all foreign key references before deleting the user
    // Delete audit logs
    await connection.query('DELETE FROM audit_logs WHERE user_id = ?', [userId]);

    // Delete CL approvals where user is the approver
    await connection.query('DELETE FROM cl_approvals WHERE approver_id = ?', [userId]);

    // Delete CL employee logs where user is the employee
    await connection.query('DELETE FROM cl_employee_logs WHERE employee_id = ?', [userId]);

    // Delete CL manager logs where user is the manager
    await connection.query('DELETE FROM cl_manager_logs WHERE manager_id = ?', [userId]);

    // Delete CL HR logs where user is the HR
    await connection.query('DELETE FROM cl_hr_logs WHERE hr_id = ?', [userId]);

    // Delete CL submissions where user submitted
    await connection.query('DELETE FROM cl_submissions WHERE submitted_by = ?', [userId]);

    // Delete competency approvals where user is the approver
    await connection.query('DELETE FROM competency_approvals WHERE approver_id = ?', [userId]);

    // Delete IDP approvals where user is the approver
    await connection.query('DELETE FROM idp_approvals WHERE approver_id = ?', [userId]);

    // Delete CL headers where user is employee or manager (this will cascade to related records)
    await connection.query('DELETE FROM cl_headers WHERE employee_id = ? OR manager_id = ?', [userId, userId]);

    // Delete competency leveling where user is employee or manager
    await connection.query('DELETE FROM competency_leveling WHERE employee_id = ? OR manager_id = ?', [userId, userId]);

    // Delete IDP headers where user is employee or manager
    await connection.query('DELETE FROM idp_headers WHERE employee_id = ? OR manager_id = ?', [userId, userId]);

    // Delete notifications
    await connection.query('DELETE FROM notifications WHERE user_id = ?', [userId]);

    // Now delete the user
    const [result] = await connection.query(
      'DELETE FROM users WHERE id = ?',
      [userId]
    );

    if (result.affectedRows === 0) {
      await connection.rollback();
      const err = new Error('User not found');
      err.statusCode = 404;
      throw err;
    }

    await connection.commit();
    return { message: 'User deleted successfully', userId };
  } catch (err) {
    await connection.rollback();
    throw err;
  } finally {
    connection.release();
  }
}

async function updateUser(userId, {
  employee_id,
  name,
  email,
  position_id,
  department_id,
  role,
  roles,
  password,
  supervisor_id,
  manager_id,
  am_id,
  review_period_id
}) {
  const roleList = normalizeRoles(roles, role);
  if (roleList.length === 0) {
    const err = new Error('At least one valid role is required');
    err.statusCode = 400;
    throw err;
  }
  role = pickPrimaryRole(roleList);

  // Check if email is being changed and if it conflicts with another user
  const [existingUsers] = await db.query(
    'SELECT id FROM users WHERE email = ? AND id != ?',
    [email, userId]
  );

  if (existingUsers.length > 0) {
    const err = new Error('A user with this email already exists');
    err.statusCode = 400;
    throw err;
  }

  let updateQuery = `
    UPDATE users
    SET employee_id = ?, name = ?, email = ?, position_id = ?, 
      department_id = ?, role = ?, supervisor_id = ?, 
      manager_id = ?, am_id = ?, review_period_id = ?, updated_at = NOW()
  `;

  let params = [
    employee_id,
    name,
    email,
    position_id,
    department_id,
    role,
    supervisor_id || null,
    manager_id || null,   // ✅ ADD THIS
    am_id || null,        // ✅ ADD THIS
    review_period_id || null
  ];

  // Only update password if provided
  if (password) {
    const passwordHash = await bcrypt.hash(password, 10);
    updateQuery += ', password = ?';
    params.push(passwordHash);
  }

  updateQuery += ' WHERE id = ?';
  params.push(userId);

  await db.query(updateQuery, params);

  // Sync the multi-role assignments.
  await syncUserRoles(null, userId, roleList);

  // Return updated user
  const [rows] = await db.query(
    `
    SELECT
      u.id,
      u.employee_id,
      u.name,
      u.email,
      u.position_id,
      u.department_id,
      u.role,
      u.is_active,
      u.supervisor_id,
      u.review_period_id,
      d.name  AS department_name,
      p.title AS position_title,
      rp.name AS review_period_name,
      s.name  AS supervisor_name,
      u.created_at,
      u.updated_at
    FROM users u
    LEFT JOIN departments d ON u.department_id = d.id
    LEFT JOIN positions   p ON u.position_id = p.id
    LEFT JOIN users       s ON u.supervisor_id = s.id
    LEFT JOIN cycles rp ON u.review_period_id = rp.id
    WHERE u.id = ?
    `,
    [userId]
  );

  const updated = rows[0];
  if (updated) updated.roles = roleList;
  return updated;
}

// Change user password
async function changeUserPassword(userId, currentPassword, newPassword) {
  // First, get the current user to verify the current password
  const [rows] = await db.query(
    'SELECT id, password FROM users WHERE id = ? AND is_active = 1',
    [userId]
  );

  if (rows.length === 0) {
    const err = new Error('User not found');
    err.statusCode = 404;
    throw err;
  }

  const user = rows[0];
  
  // Verify current password
  const isCurrentPasswordValid = await bcrypt.compare(currentPassword, user.password);
  if (!isCurrentPasswordValid) {
    const err = new Error('Current password is incorrect');
    err.statusCode = 400;
    throw err;
  }

  // Hash new password
  const passwordHash = await bcrypt.hash(newPassword, 10);
  
  // Update password
  await db.query(
    'UPDATE users SET password = ?, updated_at = NOW() WHERE id = ?',
    [passwordHash, userId]
  );

  return { success: true };
}

// Get employees under a specific supervisor
async function getSupervisorEmployeesList(supervisorId) {
  const [rows] = await db.query(
    `
    SELECT 
      u.id,
      u.employee_id,
      u.name,
      u.email,
      u.role,
      d.name AS department_name,
      p.title AS position_title
    FROM users u
    LEFT JOIN departments d ON u.department_id = d.id
    LEFT JOIN positions p ON u.position_id = p.id
    WHERE u.supervisor_id = ? AND u.is_active = 1
    ORDER BY u.name ASC
    `,
    [supervisorId]
  );
  return rows;
}

module.exports = {
  createUser,
  listUsers,
  deleteUser,
  getUserById,
  updateUser,
  changeUserPassword,
  getSupervisorEmployeesList
};
