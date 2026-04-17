# Auth App — Full-Stack Login System

A production-style authentication system with a **Node.js + Express + PostgreSQL** backend and a **Flutter** frontend featuring a glassmorphism UI with animated aurora backgrounds.

---

## Architecture

```
login/
├── server.js           # Express API — /register, /login, /health
├── db.js               # PostgreSQL connection pool (env-driven)
├── validators.js       # Zod request validation schemas
├── schema.sql          # Database table definitions
├── package.json        # Node.js dependencies
├── .env.example        # Environment variable template
├── .gitignore
└── mobile/             # Flutter app (iOS + Android)
    ├── pubspec.yaml
    └── lib/
        ├── main.dart           # App entry, dark theme, font setup
        ├── api_client.dart     # HTTP client (auto-detects emulator vs device)
        ├── auth_service.dart   # JWT token storage (Keychain / Keystore)
        ├── login_screen.dart   # Register + Login screen
        ├── home_screen.dart    # Post-login screen with token display
        ├── design_tokens.dart  # Colors, typography, radii constants
        └── widgets/
            ├── aurora_background.dart  # Animated gradient orbs + grain
            ├── glass_card.dart         # Frosted glass card component
            ├── glass_text_field.dart   # Glass-styled input with focus glow
            └── glass_button.dart       # Pill button with haptic feedback
```

---

## Features

- **Register** with name, email, and password
- **Login** with email and password
- Passwords hashed with **bcrypt** (12 rounds) — never stored in plain text
- **JWT** token-based authentication (configurable expiry)
- **Rate limiting** on login endpoint (10 attempts per 15 min per IP)
- **Zod** input validation on all endpoints
- Timing-safe login errors (prevents user enumeration)
- Flutter UI with **glassmorphism** design, animated aurora background, and staggered entry animations
- Secure token storage via **flutter_secure_storage** (iOS Keychain / Android Keystore)
- Auto-detects Android emulator and uses correct host alias (`10.0.2.2`)

---

## Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| **Node.js** | 18+ | [nodejs.org](https://nodejs.org) or `brew install node` |
| **PostgreSQL** | 14+ | `brew install postgresql@17` |
| **Flutter** | 3.10+ | [flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install) |
| **Android Studio** | Latest | Required for Android emulator + SDK |
| **Xcode** | 15+ | Required for iOS simulator (macOS only) |

---

## Setup

### 1. Clone the repository

```bash
git clone <your-repo-url>
cd login
```

### 2. Backend setup

#### Install Node.js dependencies

```bash
npm install
```

#### Start PostgreSQL

```bash
# If installed via Homebrew:
brew services start postgresql@17

# Verify it's running:
pg_isready
# Expected output: /tmp:5432 - accepting connections
```

#### Create the database and table

```bash
createdb auth_db
psql auth_db -f schema.sql
```

You can verify the table was created:

```bash
psql auth_db -c "\d users"
```

Expected output:

```
 Column     |           Type           |                     Default
------------+--------------------------+-------------------------------------------------
 id         | integer                  | nextval('users_id_seq'::regclass)
 name       | text                     |
 email      | text                     |
 password   | text                     |
 created_at | timestamp with time zone | now()
```

#### Configure environment variables

```bash
cp .env.example .env
```

Edit `.env` with your values:

```env
# Generate a random secret:
#   openssl rand -base64 32
JWT_SECRET=your-random-secret-here-min-32-chars
JWT_EXPIRES_IN=1d

# PostgreSQL connection
# On macOS with Homebrew, PGUSER is your macOS username (run: whoami)
# PGPASSWORD is blank by default with Homebrew Postgres
PGUSER=your_mac_username
PGPASSWORD=
PGHOST=localhost
PGPORT=5432
PGDATABASE=auth_db

PORT=3000
```

#### Start the backend server

```bash
node server.js
# Output: Server running on port 3000
```

Or use the dev script with auto-reload:

```bash
npm run dev
```

#### Verify the backend works

Open a new terminal and test:

```bash
# Register a user
curl -X POST http://localhost:3000/register \
  -H "Content-Type: application/json" \
  -d '{"name":"John Doe","email":"john@example.com","password":"mypassword123"}'

# Expected: {"id":1,"name":"John Doe","email":"john@example.com","created_at":"..."}

# Login
curl -X POST http://localhost:3000/login \
  -H "Content-Type: application/json" \
  -d '{"email":"john@example.com","password":"mypassword123"}'

# Expected: {"token":"eyJhbG..."}

# Health check
curl http://localhost:3000/health
# Expected: {"ok":true}
```

---

### 3. Flutter frontend setup

#### Install Flutter dependencies

```bash
cd mobile
flutter pub get
```

#### Run on iOS Simulator

```bash
flutter run
# Automatically connects to http://localhost:3000
```

#### Run on Android Emulator

```bash
# List available emulators
flutter emulators

# Launch an emulator
flutter emulators --launch <emulator_id>

# Run the app
flutter run -d emulator-5554
# Automatically connects to http://10.0.2.2:3000 (Android emulator host alias)
```

#### Run on a physical device

For a real device on the same Wi-Fi network, pass your Mac's local IP:

```bash
# Find your Mac's IP:
ipconfig getifaddr en0

# Run with custom API base:
flutter run --dart-define=API_BASE=http://192.168.1.42:3000
```

#### Run on Chrome (web)

```bash
flutter run -d chrome
# Connects to http://localhost:3000
```

---

## How it works

### Data flow

```
Flutter App                     Node.js Server              PostgreSQL
───────────                     ──────────────              ──────────

1. REGISTER
   User enters name,
   email, password
        │
        ▼
   POST /register ────────►    Validate with Zod
   {name, email, password}     bcrypt.hash(password, 12)
                               INSERT INTO users ─────────► Row stored:
                               (name, email, hash)           id | name | email | $2b$12$...
                                                             (raw password NEVER stored)
        ◄────────────────────  {id, name, email, created_at}

2. LOGIN
   User enters email,
   password
        │
        ▼
   POST /login ──────────►    Validate with Zod
   {email, password}          SELECT FROM users ──────────► Find by email
                              bcrypt.compare(password, hash)
                              jwt.sign({userId}, secret)
        ◄────────────────────  {token: "eyJhbG..."}

3. TOKEN STORED
   Token saved to
   flutter_secure_storage
   (Keychain on iOS,
    Keystore on Android)

4. SUBSEQUENT REQUESTS
   Authorization: Bearer <token>
   (ready for protected routes)
```

### Security measures

| Measure | Implementation |
|---------|---------------|
| Password hashing | bcrypt with 12 salt rounds (~250ms per hash) |
| User enumeration prevention | Generic "Invalid email or password" error + dummy bcrypt compare when user doesn't exist (constant-time) |
| Rate limiting | 10 login attempts per 15 minutes per IP |
| Input validation | Zod schemas on all endpoints |
| Token storage | iOS Keychain / Android EncryptedSharedPreferences |
| Cleartext HTTP | Blocked by default on Android; only allowed for emulator host (`10.0.2.2`) |
| JWT secret | Required at startup — server refuses to start without it |

---

## API Reference

### `POST /register`

Create a new user account.

**Request body:**

```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "mypassword123"
}
```

**Responses:**

| Status | Body | Description |
|--------|------|-------------|
| 201 | `{"id": 1, "name": "...", "email": "...", "created_at": "..."}` | User created |
| 400 | `{"error": "..."}` | Validation failed |
| 409 | `{"error": "Email already registered"}` | Duplicate email |

### `POST /login`

Authenticate and receive a JWT token.

**Request body:**

```json
{
  "email": "john@example.com",
  "password": "mypassword123"
}
```

**Responses:**

| Status | Body | Description |
|--------|------|-------------|
| 200 | `{"token": "eyJhbG..."}` | Login successful |
| 400 | `{"error": "..."}` | Validation failed |
| 401 | `{"error": "Invalid email or password"}` | Bad credentials |
| 429 | `{"error": "Too many login attempts..."}` | Rate limited |

### `GET /health`

Health check endpoint.

**Response:** `{"ok": true}`

---

## Tech Stack

### Backend

- **Express** — HTTP server and routing
- **pg** — PostgreSQL client with connection pooling
- **bcrypt** — Password hashing (12 rounds)
- **jsonwebtoken** — JWT creation and verification
- **zod** — Request validation
- **express-rate-limit** — Brute-force protection
- **dotenv** — Environment variable management

### Frontend

- **Flutter** — Cross-platform UI framework
- **http** — HTTP client for API calls
- **flutter_secure_storage** — Encrypted token storage
- **google_fonts** — Instrument Serif + Manrope typography

### Database

- **PostgreSQL** — Relational database with `users` table

---

## Troubleshooting

### `EADDRINUSE: address already in use :::3000`

Another process is using port 3000. Kill it:

```bash
lsof -ti:3000 | xargs kill -9
```

### `Connection failed. Is the server running?` (Flutter)

1. Make sure the backend is running: `node server.js`
2. On Android emulator, the app auto-uses `10.0.2.2` — ensure `network_security_config.xml` is in place
3. On a physical device, use `--dart-define=API_BASE=http://YOUR_IP:3000`

### `FATAL: role "postgres" does not exist`

Homebrew PostgreSQL creates a role matching your macOS username, not `postgres`. Update `.env`:

```env
PGUSER=your_mac_username    # run: whoami
```

### `FATAL: database "auth_db" does not exist`

Create it:

```bash
createdb auth_db
psql auth_db -f schema.sql
```

### Flutter build fails on Android

```bash
cd mobile
flutter clean
flutter pub get
flutter run
```

---

## License

MIT
