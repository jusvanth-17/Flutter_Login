import express from 'express';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import rateLimit from 'express-rate-limit';
import dotenv from 'dotenv';

import pool from './db.js';
import { parseCredentials, parseRegister } from './validators.js';

dotenv.config();

if (!process.env.JWT_SECRET) {
  console.error('Missing JWT_SECRET in .env — refusing to start.');
  process.exit(1);
}

const app = express();
app.use(express.json());

const BCRYPT_ROUNDS = 12;

/**
 * TODO (DECISION #3 — you write this):
 *   Configure a rate limiter for /login to slow down credential-stuffing.
 *   Trade-offs:
 *     - Too strict → legitimate users locked out after typos
 *     - Too loose → attackers try 1000s of passwords/minute
 *
 *   Fill in `windowMs`, `max`, and `message`. Typical starting point is
 *   "N attempts per M minutes per IP". Keep it 3–6 lines.
 *
 * Docs: https://www.npmjs.com/package/express-rate-limit
 */
const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 10, // 10 attempts per 15 min per IP
  message: { error: 'Too many login attempts. Try again in 15 minutes.' },
  standardHeaders: true,
  legacyHeaders: false,
});

// ---------- Register ----------
app.post('/register', async (req, res) => {
  const { data, error } = parseRegister(req.body);
  if (error) return res.status(400).json({ error });

  try {
    const hashed = await bcrypt.hash(data.password, BCRYPT_ROUNDS);
    const result = await pool.query(
      'INSERT INTO users (name, email, password) VALUES ($1, $2, $3) RETURNING id, name, email, created_at',
      [data.name, data.email, hashed]
    );
    return res.status(201).json(result.rows[0]);
  } catch (err) {
    // Postgres unique_violation
    if (err.code === '23505') {
      return res.status(409).json({ error: 'Email already registered' });
    }
    console.error('register error:', err);
    return res.status(500).json({ error: 'Internal server error' });
  }
});

// ---------- Login ----------
app.post('/login', loginLimiter, async (req, res) => {
  const { data, error } = parseCredentials(req.body);
  if (error) return res.status(400).json({ error });

  try {
    const result = await pool.query(
      'SELECT id, password FROM users WHERE email = $1',
      [data.email]
    );

    /**
     * TODO (DECISION #2 — you write this):
     *   Decide how to respond when login fails.
     *
     *   Option A — Generic error for both "no such user" AND "wrong password":
     *     return res.status(401).json({ error: 'Invalid email or password' });
     *     ✅ Doesn't leak which emails are registered (prevents user enumeration)
     *     ❌ Slightly worse UX — user can't tell if they typoed email vs password
     *
     *   Option B — Specific errors ("User not found" vs "Wrong password"):
     *     ✅ Better UX
     *     ❌ An attacker can enumerate valid emails by hitting /login — this is
     *        a real attack used to build spear-phishing target lists
     *
     *   Option C — Generic error + constant-time compare even when user doesn't
     *     exist (do a dummy bcrypt.compare against a fake hash).
     *     ✅ Defends against timing attacks that reveal "user exists"
     *     ❌ More code
     *
     *   Implement the login failure path below. Replace the placeholder.
     *   Expected: ~5–10 lines that handle both "no user" and "bad password".
     */

    // Option A — generic error to prevent user enumeration.
    const user = result.rows[0];
    const storedHash = user?.password ?? '$2b$12$dummyhashtopreventtimingattacks000000000000000000';
    const isMatch = await bcrypt.compare(data.password, storedHash);

    if (!user || !isMatch) {
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    const token = jwt.sign(
      { userId: user.id },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN ?? '1d' }
    );
    return res.json({ token });
  } catch (err) {
    console.error('login error:', err);
    return res.status(500).json({ error: 'Internal server error' });
  }
});

// ---------- Health ----------
app.get('/health', (_req, res) => res.json({ ok: true }));

const PORT = Number(process.env.PORT ?? 3000);
app.listen(PORT, () => console.log(`Server running on port ${PORT}`));
