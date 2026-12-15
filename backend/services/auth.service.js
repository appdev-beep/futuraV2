const { db } = require('../config/db');
const bcrypt = require('bcryptjs');

async function findUserByEmail(email) {
  const [rows] = await db.query(
    `SELECT id, employee_id, name, email, position_id, department_id, role, password, is_active
     FROM users
     WHERE email = ?`,
    [email]
  );
  return rows[0] || null;
}

// Fetch all role NAMES assigned to a user via the user_roles -> roles join.
// Falls back to the user's primary `role` column if no rows exist (e.g. a user
// created before the migration / backfill ran).
async function getUserRoles(userId, primaryRole = null) {
  const [rows] = await db.query(
    `SELECT r.name AS role
       FROM user_roles ur
       JOIN roles r ON r.id = ur.role_id
      WHERE ur.user_id = ?`,
    [userId]
  );
  let roles = rows.map((r) => r.role);
  if (roles.length === 0 && primaryRole) {
    roles = [primaryRole];
  }
  // Ensure the primary role is always present in the list.
  if (primaryRole && !roles.includes(primaryRole)) {
    roles.push(primaryRole);
  }
  return roles;
}

async function validateUserCredentials(email, password) {
  const user = await findUserByEmail(email);
  if (!user) return null;
  if (!user.is_active) return null;

  const ok = await bcrypt.compare(password, user.password || '');
  if (!ok) return null;

  // Attach the full set of roles (multi-role support).
  user.roles = await getUserRoles(user.id, user.role);

  // Don’t return password
  delete user.password;
  return user;
}

module.exports = {
  findUserByEmail,
  validateUserCredentials,
  getUserRoles
};

// Change user password after verifying current password
async function changeUserPassword(userId, currentPassword, newPassword) {
  const [rows] = await db.query(
    `SELECT password FROM users WHERE id = ?`,
    [userId]
  );
  const user = rows[0];
  if (!user) throw new Error('User not found');

  const ok = await bcrypt.compare(currentPassword, user.password || '');
  if (!ok) {
    const err = new Error('Current password is incorrect');
    err.status = 400;
    throw err;
  }

  const hashed = await bcrypt.hash(newPassword, 10);
  await db.query(`UPDATE users SET password = ? WHERE id = ?`, [hashed, userId]);
  return true;
}

module.exports.changeUserPassword = changeUserPassword;
