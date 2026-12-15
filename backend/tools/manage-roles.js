// backend/tools/manage-roles.js
//
// Small CLI helper for assigning multiple roles to a user (multi-role support).
// Handy for local testing of the role switcher.
//
// Usage (run from the backend/ folder):
//   node tools/manage-roles.js list <email>
//   node tools/manage-roles.js add <email> <Role>
//   node tools/manage-roles.js remove <email> <Role>
//   node tools/manage-roles.js set <email> <Role1> <Role2> ...
//
// Roles: Employee | Supervisor | AM | Manager | HR | Admin
//
// Example: give an existing employee Supervisor access too:
//   node tools/manage-roles.js add jane@futura.local Supervisor

require('dotenv').config();
const mysql = require('mysql2/promise');

const ALLOWED_ROLES = ['Employee', 'Supervisor', 'AM', 'Manager', 'HR', 'Admin'];
const ROLE_PRIORITY = ['Admin', 'HR', 'Manager', 'AM', 'Supervisor', 'Employee'];

function pickPrimary(roles) {
  for (const r of ROLE_PRIORITY) if (roles.includes(r)) return r;
  return roles[0] || null;
}

function validate(roles) {
  const bad = roles.filter((r) => !ALLOWED_ROLES.includes(r));
  if (bad.length) {
    console.error(`❌ Invalid role(s): ${bad.join(', ')}`);
    console.error(`   Allowed: ${ALLOWED_ROLES.join(', ')}`);
    process.exit(1);
  }
}

(async () => {
  const [, , action, email, ...roleArgs] = process.argv;

  if (!action || !email) {
    console.log('Usage:');
    console.log('  node tools/manage-roles.js list <email>');
    console.log('  node tools/manage-roles.js add <email> <Role>');
    console.log('  node tools/manage-roles.js remove <email> <Role>');
    console.log('  node tools/manage-roles.js set <email> <Role1> <Role2> ...');
    process.exit(1);
  }

  const conn = await mysql.createConnection({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
  });

  try {
    const [users] = await conn.query(
      'SELECT id, name, role FROM users WHERE email = ?',
      [email]
    );
    if (!users.length) {
      console.error(`❌ No user found with email: ${email}`);
      process.exit(1);
    }
    const user = users[0];

    const showRoles = async () => {
      const [rows] = await conn.query(
        `SELECT r.name AS role
           FROM user_roles ur
           JOIN roles r ON r.id = ur.role_id
          WHERE ur.user_id = ?
          ORDER BY r.name`,
        [user.id]
      );
      const roles = rows.map((r) => r.role);
      console.log(`👤 ${user.name} (${email})`);
      console.log(`   primary role (users.role): ${user.role}`);
      console.log(`   roles (user_roles):        ${roles.length ? roles.join(', ') : '(none)'}`);
    };

    if (action === 'list') {
      await showRoles();
      return;
    }

    // Read current roles (names)
    const [current] = await conn.query(
      `SELECT r.name AS role
         FROM user_roles ur
         JOIN roles r ON r.id = ur.role_id
        WHERE ur.user_id = ?`,
      [user.id]
    );
    let roles = current.map((r) => r.role);
    if (roles.length === 0 && user.role) roles = [user.role];

    if (action === 'add') {
      const role = roleArgs[0];
      validate([role]);
      if (!roles.includes(role)) roles.push(role);
    } else if (action === 'remove') {
      const role = roleArgs[0];
      validate([role]);
      roles = roles.filter((r) => r !== role);
      if (roles.length === 0) {
        console.error('❌ A user must keep at least one role.');
        process.exit(1);
      }
    } else if (action === 'set') {
      validate(roleArgs);
      roles = [...new Set(roleArgs)];
      if (roles.length === 0) {
        console.error('❌ Provide at least one role for "set".');
        process.exit(1);
      }
    } else {
      console.error(`❌ Unknown action: ${action}`);
      process.exit(1);
    }

    // Map role names -> roles.id
    const [roleRows] = await conn.query(
      'SELECT id, name FROM roles WHERE name IN (?)',
      [roles]
    );
    const idByName = {};
    roleRows.forEach((r) => { idByName[r.name] = r.id; });
    const missing = roles.filter((n) => idByName[n] == null);
    if (missing.length) {
      console.error(`❌ These roles are not in the roles table: ${missing.join(', ')}`);
      process.exit(1);
    }

    // Apply: replace user_roles and update the primary role column.
    await conn.beginTransaction();
    await conn.query('DELETE FROM user_roles WHERE user_id = ?', [user.id]);
    for (const role of roles) {
      await conn.query(
        'INSERT INTO user_roles (user_id, role_id) VALUES (?, ?)',
        [user.id, idByName[role]]
      );
    }
    await conn.query('UPDATE users SET role = ?, updated_at = NOW() WHERE id = ?', [
      pickPrimary(roles),
      user.id,
    ]);
    await conn.commit();

    console.log('✅ Updated.');
    await showRoles();
  } catch (err) {
    try { await conn.rollback(); } catch {}
    console.error('❌ Error:', err.message);
    process.exitCode = 1;
  } finally {
    await conn.end();
  }
})();
