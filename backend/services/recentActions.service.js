const { db } = require('../config/db');

async function logRecentAction({
  actor_id,
  module = 'CL',
  action_type,
  cl_id = null,
  employee_id = null,
  title,
  description = null,
  url = null,
}) {
  await db.query(
    `INSERT INTO recent_actions
      (actor_id, module, action_type, cl_id, employee_id, title, description, url, created_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())`,
    [actor_id, module, action_type, cl_id, employee_id, title, description, url]
  );
}

async function getRecentActions(actorId, limit = 20, module = null) {
  // Get user role and assignment info
  const [userRows] = await db.query(
    `SELECT role, department_id, manager_id, am_id FROM users WHERE id = ?`,
    [actorId]
  );
  
  const user = userRows[0];
  if (!user) {
    return [];
  }

  // Multi-role aware: gather every role this user holds (user_roles + primary).
  const [roleRows] = await db.query(
    `SELECT r.name FROM user_roles ur JOIN roles r ON r.id = ur.role_id WHERE ur.user_id = ?`,
    [actorId]
  );
  const roleSet = new Set(roleRows.map((r) => r.name));
  if (user.role) roleSet.add(user.role);

  let sql = '';
  let params = [];

  // HR has the broadest view (department AM/HR actions). Everyone else (incl.
  // Manager/AM) sees only their own actions.
  if (roleSet.has('HR')) {
    sql = `
      SELECT ra.id, ra.module, ra.title, ra.description, ra.url, ra.created_at,
             u.name as actor_name, u.role as actor_role
      FROM recent_actions ra
      JOIN users u ON ra.actor_id = u.id
      WHERE (ra.actor_id = ? OR (u.department_id = ? AND (
              u.role IN ('AM', 'HR') OR u.id IN (
                SELECT ur.user_id FROM user_roles ur JOIN roles r ON r.id = ur.role_id
                WHERE r.name IN ('AM', 'HR')))))
    `;
    params = [actorId, user.department_id];
  } else {
    sql = `
      SELECT ra.id, ra.module, ra.title, ra.description, ra.url, ra.created_at,
             u.name as actor_name, u.role as actor_role
      FROM recent_actions ra
      JOIN users u ON ra.actor_id = u.id
      WHERE ra.actor_id = ?
    `;
    params = [actorId];
  }

  if (module && (module === 'CL' || module === 'IDP')) {
    sql += ' AND ra.module = ?';
    params.push(module);
  }
  sql += ' ORDER BY ra.created_at DESC LIMIT ?';
  params.push(Number(limit));

  const [rows] = await db.query(sql, params);
  return rows || [];
}

module.exports = { logRecentAction, getRecentActions };
