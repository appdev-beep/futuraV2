# FUTURA Deployment Runbook — Ubuntu + Apache + pm2

Target layout:
- Repository: `/var/www/html/futuraV4`
- Backend (Node/Express, pm2): `/var/www/html/futuraV4/backend` on port `2000`
- Frontend build (served by Apache at URL path `/futura`): `/var/www/html/futuraV4/frontend/dist`

> The app's URL base is `/futura` regardless of the folder name (`vite base: '/futura/'`,
> router `basename: '/futura'`). So the folder is `futuraV4` but users still visit `/futura`.

---

## 1. Get the code on the server

```bash
cd /var/www/html
git clone <your-repo-url> futuraV4
# or, if it already exists:
cd /var/www/html/futuraV4 && git pull
```

---

## 2. Backend `.env`  (`/var/www/html/futuraV4/backend/.env`)

Create/edit with PRODUCTION values:

```
DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=<prod_db_user>
DB_PASSWORD=<prod_db_password>
DB_NAME=<prod_db_name>
DB_WAIT_FOR_CONNECTIONS=true
DB_CONNECTION_LIMIT=10
DB_QUEUE_LIMIT=0

JWT_SECRET=<paste a strong secret>
JWT_EXPIRES_IN=8h
NODE_ENV=production
PORT=2000

# keep your existing production SMTP settings (Gmail relay works from the allowlisted server)
SMTP_HOST=smtp-relay.gmail.com
SMTP_PORT=587
SMTP_SECURE=false
NOTIFIER_EMAIL=notification.alert@equicomservices.com
```

Generate a strong JWT secret:
```bash
node -e "console.log(require('crypto').randomBytes(48).toString('base64url'))"
```

---

## 3. Database — run the role migration (PROD DB)

Back up first, then run ONLY the migration. Do **not** re-import data and do **not**
run `db_compat.sql` / `futura_mtm_final.sql` / `restore_triggers.sql` (those were for
rebuilding the local copy; production already has its data + working triggers).

```bash
cd /var/www/html/futuraV4/backend
mysqldump -u <prod_db_user> -p <prod_db_name> > ~/futura_backup_$(date +%F).sql
mysql -u <prod_db_user> -p <prod_db_name> < migrations/20260602_add_user_roles_table.sql
```

Verify:
```bash
mysql -u <prod_db_user> -p <prod_db_name> -e \
"SELECT u.email, GROUP_CONCAT(r.name) AS roles FROM users u \
 LEFT JOIN user_roles ur ON ur.user_id=u.id \
 LEFT JOIN roles r ON r.id=ur.role_id GROUP BY u.id LIMIT 5;"
```

---

## 4. Start/restart the backend with pm2

```bash
cd /var/www/html/futuraV4/backend
npm install --omit=dev

# First deploy:
pm2 start server.js --name futura-backend
# Subsequent deploys:
pm2 restart futura-backend

pm2 save
pm2 logs futura-backend --lines 40    # expect "MySQL pool connected" + "listening"
```

Make the uploads dir writable by the pm2 user (so PDF uploads work):
```bash
mkdir -p /var/www/html/futuraV4/backend/uploads/idp /var/www/html/futuraV4/backend/uploads/cl
# if pm2 runs as your login user this is already fine; otherwise chown to that user
```

---

## 5. Build the frontend

Ensure `/var/www/html/futuraV4/frontend/.env` has:
```
VITE_API_BASE_URL=/futura
VITE_PORT=6970
```

Build:
```bash
cd /var/www/html/futuraV4/frontend
npm install
npm run build        # outputs to frontend/dist
```

Let Apache read it:
```bash
sudo chown -R www-data:www-data /var/www/html/futuraV4/frontend/dist
```

---

## 6. Apache configuration

Enable modules once:
```bash
sudo a2enmod proxy proxy_http rewrite headers
```

Add to your site's vhost (`/etc/apache2/sites-available/<your-site>.conf`),
inside the `<VirtualHost>` block. **Order matters:** the two ProxyPass lines must
come before the Alias.

```apache
# --- FUTURA ---
# API  ->  Node backend (/futura/api/...  ->  localhost:2000/api/...)
ProxyPass        /futura/api      http://127.0.0.1:2000/api
ProxyPassReverse /futura/api      http://127.0.0.1:2000/api

# Uploaded PDFs -> Node backend static
ProxyPass        /futura/uploads  http://127.0.0.1:2000/uploads
ProxyPassReverse /futura/uploads  http://127.0.0.1:2000/uploads

# Built SPA at /futura with client-side routing fallback
Alias /futura /var/www/html/futuraV4/frontend/dist
<Directory /var/www/html/futuraV4/frontend/dist>
    Options -Indexes
    AllowOverride All
    Require all granted

    RewriteEngine On
    RewriteBase /futura/
    RewriteCond %{REQUEST_FILENAME} !-f
    RewriteCond %{REQUEST_FILENAME} !-d
    RewriteRule . /futura/index.html [L]
</Directory>
```

Apply:
```bash
sudo apachectl configtest && sudo systemctl reload apache2
```

---

## 7. Verify

- Visit `https://<your-domain>/futura/` → login page loads.
- Log in (existing users must log out / log in again to get the new `roles` token).
- Test: switch roles via "Acting as", create + submit an IDP, upload + view a PDF,
  confirm an email arrives.
- If the API 404s, re-check the ProxyPass prefix and that it's ordered before Alias.
- Backend logs: `pm2 logs futura-backend`. Apache logs: `/var/log/apache2/error.log`.

---

## Rollback

```bash
# DB:
mysql -u <prod_db_user> -p <prod_db_name> < ~/futura_backup_<date>.sql
# Code:
cd /var/www/html/futuraV4 && git checkout <previous-commit> && \
  (cd backend && npm install --omit=dev && pm2 restart futura-backend) && \
  (cd frontend && npm run build)
```
