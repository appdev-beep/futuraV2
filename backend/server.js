// server.js (backend root)

const dotenv = require('dotenv');
dotenv.config();

const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const path = require('path');

// ✅ imports
const routes = require('./routes/index');
const { errorHandler } = require('./middleware/error.middleware');
const { requireAuth } = require('./middleware/auth.middleware');

// ✅ FIRST create app
const app = express();

// ✅ middleware
app.use(cors());
app.use(express.json());
app.use(morgan('dev'));

// static
// Uploaded CL/IDP PDFs are only served to logged-in users (Bearer token).
app.use('/uploads', requireAuth, express.static(path.join(__dirname, 'uploads')));

// ✅ mount API routes (AFTER app is created)
app.use('/api', routes);

// ✅ error handler LAST
app.use(errorHandler);

// ✅ start server
const PORT = process.env.PORT || 2000;

app.listen(PORT, '0.0.0.0', () => {
  console.log(`FUTURA backend listening:`);
  console.log(`  Local:   http://127.0.0.1:${PORT}`);
  console.log(`  LAN:     http://10.10.1.243:${PORT}`);
});