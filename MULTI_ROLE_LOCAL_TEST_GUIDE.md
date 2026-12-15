# Safe Step-by-Step: Test Multiple Roles Locally (phpMyAdmin)

This guide gets the multi-role feature running on your PC **without risking your
existing data**. The strategy:

1. Back up your current database (your rollback safety net).
2. Create a **separate** `futura` database and import a copy of your data into it.
3. Run the migration on that copy only.
4. Point the app at the copy and test.

Your original database is only ever **read** — never modified. If anything looks
wrong, you delete the `futura` copy and you're back where you started.

> Replace `your_existing_db` below with the actual name of your current database
> as it appears in the left panel of phpMyAdmin.

---

## Step 1 — Back up your existing database (safety net)

1. Open phpMyAdmin.
2. In the left panel, click **`your_existing_db`**.
3. Top menu → **Export**.
4. Export method: **Quick**. Format: **SQL**.
5. Click **Go** and save the file somewhere safe, e.g.
   `C:\Users\da_nrb\Desktop\BACKUP_your_existing_db.sql`.

Keep this file. It is your full restore point. **Do not skip this step.**

---

## Step 2 — Create the separate test database `futura`

1. In the left panel, click **New**.
2. Database name: `futura`
3. Collation: `utf8mb4_unicode_ci`
4. Click **Create**.

---

## Step 3 — Copy your data into `futura`

You already have the export from Step 1 — reuse it.

1. In the left panel, click **`futura`** (make sure it's the selected database).
2. Top menu → **Import**.
3. **Choose File** → select `BACKUP_your_existing_db.sql` from Step 1.
4. Click **Go**.

If you see **"Unknown collation: utf8mb4_0900_ai_ci"**, your backup came from
MySQL 8.0 but your local server is older/MariaDB. Stop and tell me — I'll patch
the backup file (same fix I applied to `db.sql`). Otherwise continue.

> **File too large to upload?** phpMyAdmin limits upload size. If so, use the
> command line instead (run from the `backend` folder):
> ```
> "C:\Program Files\MySQL\MySQL Workbench 8.0 CE\mysql.exe" -u root -p futura < "C:\Users\da_nrb\Desktop\BACKUP_your_existing_db.sql"
> ```

---

## Step 4 — Run the multi-role migration (on `futura` only)

1. In the left panel, click **`futura`**.
2. Top menu → **SQL**.
3. Open `backend\migrations\20260602_add_user_roles_table.sql` in a text editor,
   copy **all** of it, paste into the SQL box.
4. Click **Go**.

This backfills the existing `user_roles` table (schema: `roles(id,name)` +
`user_roles(user_id, role_id)`) so every user has a row for their primary role.
Verify it worked — still on `futura`, run this in the SQL tab:

```sql
SELECT u.email, u.role AS primary_role, GROUP_CONCAT(r.name) AS all_roles
FROM users u
LEFT JOIN user_roles ur ON ur.user_id = u.id
LEFT JOIN roles r ON r.id = ur.role_id
GROUP BY u.id
ORDER BY u.id
LIMIT 15;
```

You should see each user with their role(s) under `all_roles` — users who
already have multiple roles (e.g. HR + Supervisor) will show both.

---

## Step 5 — Make sure the app's database user exists

The backend connects as the user defined in `backend\.env`
(`developer1` / `Developer@1234`). Create that user if it doesn't exist:

1. phpMyAdmin left panel → click the **server name at the top** (not a database).
2. Top menu → **SQL**, paste and run:

```sql
CREATE USER IF NOT EXISTS 'developer1'@'localhost' IDENTIFIED BY 'Developer@1234';
GRANT ALL PRIVILEGES ON futura.* TO 'developer1'@'localhost';
FLUSH PRIVILEGES;
```

(`backend\.env` already has `DB_NAME=futura`, so no change needed there.)

---

## Step 6 — Start the backend

Open a terminal in the `backend` folder:

```
cd "C:\Users\da_nrb\Documents\react projects\futuraV2\backend"
npm install
npm run dev
```

You should see "FUTURA backend listening" and a successful MySQL connection. If
it reports a DB error, double-check Step 5.

---

## Step 7 — Start the frontend

Edit `frontend\.env` for local development:

```
VITE_API_BASE_URL=http://localhost:2000
VITE_PORT=6970
```

Then, in a **second** terminal:

```
cd "C:\Users\da_nrb\Documents\react projects\futuraV2\frontend"
npm install
npm run dev
```

Open **http://localhost:6970/futura/** in your browser.

---

## Step 8 — Give a user two roles and test the switch

**Assign roles** — log in as an HR/Admin user, open **Employee Management**, edit
a user, and tick two boxes under **Roles** (e.g. *Supervisor* + *Employee*), then
save.

*Or* from the `backend` folder:

```
node tools/manage-roles.js set someone@youremail.com Supervisor Employee
node tools/manage-roles.js list someone@youremail.com
```

**Test** — log in as that user:
1. You land on the higher-access dashboard (Supervisor).
2. Use the **"Acting as"** dropdown in the header to switch to **Employee**.
3. Confirm you can act as a supervisor (create a request) and as an employee
   (be the subject of one).

---

## Rollback (if anything goes wrong)

Because you only worked on the `futura` copy, recovery is trivial:

- To redo from scratch: phpMyAdmin → click `futura` → **Operations** →
  **Drop the database**, then repeat from Step 2.
- Your original `your_existing_db` was never modified, and you also have the
  backup file from Step 1.

---

## Don't use these (they were for a blank DB)

- `seed-admin.js` — only needed for an empty database; your real accounts come
  in with the import.
- `db.sql` / `db_compat.sql` — that's the project's bundled schema; you're using
  your real data instead.
