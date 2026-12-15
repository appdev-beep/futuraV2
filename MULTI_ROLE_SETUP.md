# Multiple Roles Per User — Setup & Testing Guide

This change lets one employee hold **several access roles at once** (for example
**Supervisor** *and* **Employee**), so the same person can create a request as a
supervisor and also be the subject of a request as an employee. Login is still by
**email**. After logging in, a multi-role user lands on their highest-access
dashboard and can switch context with the **"Acting as"** dropdown in the header.

---

## What changed

**Database**
- New `user_roles` junction table (one row per user per role).
- `users.role` is kept as the *primary* role (highest-privilege) for backward
  compatibility and to decide the default landing dashboard.

**Backend**
- Login now returns a `roles` array and embeds it in the JWT.
- `requireRole`, `allowSelfOrRole`, and the CL/IDP approval checks accept the
  user if **any** of their roles qualifies.
- Creating/updating a user accepts a `roles` array; `listUsers`/`getUserById`
  return `roles`.

**Frontend**
- `AuthContext` tracks all roles plus an `activeRole`, with role switching.
- New `RoleSwitcher` ("Acting as") dropdown in every dashboard header
  (shown only when a user has more than one role).
- The HR Employee Management and Admin user forms now use **role checkboxes**
  (multi-select) instead of a single role dropdown.

---

## 1. Prerequisites

- **Node.js** 18+ and **npm**
- **MySQL** 8 (or MariaDB 10.4+)

---

## 2. Database setup

Open a MySQL shell (`mysql -u root -p`) and create the database + the app user
that matches `backend/.env`:

```sql
CREATE DATABASE IF NOT EXISTS futura
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'developer1'@'localhost' IDENTIFIED BY 'Developer@1234';
GRANT ALL PRIVILEGES ON futura.* TO 'developer1'@'localhost';
FLUSH PRIVILEGES;
```

Import the existing schema/data, then run the new migration:

```bash
# from the backend/ folder
mysql -u developer1 -p futura < db.sql
mysql -u developer1 -p futura < migrations/20260602_add_user_roles_table.sql
```

The migration creates `user_roles` and **backfills** every existing user with a
row matching their current role, so nothing breaks for current accounts.

---

## 3. Backend

```bash
cd backend
npm install
npm run dev        # starts on http://localhost:2000
```

`backend/.env` is already configured for local MySQL. If you have no users yet,
create the seed HR account:

```bash
node seed-admin.js      # creates hr@futura.local / Admin@1234
```

---

## 4. Frontend

For **local development**, point the frontend at your local backend. Edit
`frontend/.env`:

```env
VITE_API_BASE_URL=http://localhost:2000
VITE_PORT=6970
```

> The committed value `VITE_API_BASE_URL=/futura` is for the production reverse
> proxy and will not work for local dev.

Then:

```bash
cd frontend
npm install
npm run dev
```

Open the app at **http://localhost:6970/futura/** (note the `/futura/` base path).

---

## 5. Give a user multiple roles

**Option A — via the UI (recommended):**
Log in as HR, go to **Employee Management**, edit (or create) a user, and tick
multiple boxes under **Roles** (e.g. *Supervisor* + *Employee*). Save.

**Option B — via the CLI helper:**
```bash
cd backend
node tools/manage-roles.js list   jane@futura.local
node tools/manage-roles.js add    jane@futura.local Supervisor
node tools/manage-roles.js set    jane@futura.local Supervisor Employee
node tools/manage-roles.js remove jane@futura.local Supervisor
```

---

## 6. Test the role switcher

1. Log in as a user who has two roles (e.g. Supervisor + Employee).
2. You land on the **highest-access** dashboard (Supervisor here).
3. Use the **"Acting as"** dropdown in the header to switch to **Employee** —
   you'll be taken to the Employee dashboard. Switch back anytime.
4. Confirm the supervisor can create a request, and that the same person appears
   as an employee/subject when acting in the Employee context.

---

## Notes

- Existing logins keep working — the backfill guarantees every user has at least
  their original role.
- The primary `users.role` is automatically set to the highest-privilege role a
  user holds (Admin > HR > Manager > AM > Supervisor > Employee).
- Deleting a user automatically removes their `user_roles` rows (FK `ON DELETE CASCADE`).
