# IronForge Backend API

Backend API for IronForge fitness tracking app built with Node.js, TypeScript, Fastify, Prisma, and PostgreSQL.

## Features

- **Share Workout Links**: Generate shareable links for workout sessions
- **Report Preferences**: Manage email report preferences (weekly, monthly)
- **Report Generation**: Trigger workout report generation (stub implementation)
- **Token-based Authentication**: Bearer token boundary with optional `X-Device-ID` binding
- **Rate Limiting**: 100 requests per minute
- **CORS Allowlist**: Production allowlist via environment configuration
- **Type Safety**: Full TypeScript with Zod validation
- **Database ORM**: Prisma for type-safe database queries

## Tech Stack

- **Runtime**: Node.js 20.x
- **Language**: TypeScript 5.x
- **Web Framework**: Fastify 4.x
- **Database ORM**: Prisma 5.x
- **Database**: PostgreSQL
- **Validation**: Zod
- **Testing**: Jest + ts-jest
- **Deployment**: Replit

## Project Structure

```
backend/
├── src/
│   ├── routes/           # API route handlers
│   │   ├── health.ts     # Health check endpoint
│   │   ├── shareLinks.ts # Share link endpoints
│   │   └── reports.ts    # Report endpoints
│   ├── services/         # Business logic
│   │   ├── shareLinkService.ts
│   │   └── reportService.ts
│   ├── middleware/       # Fastify middleware
│   │   └── auth.ts       # Token authentication
│   ├── utils/            # Utility functions
│   │   └── validation.ts # Zod schemas
│   ├── types.ts          # TypeScript types
│   └── server.ts         # Main server file
├── prisma/
│   └── schema.prisma     # Database schema
├── tests/                # Test files
│   ├── setup.ts
│   ├── health.test.ts
│   ├── shareLinks.test.ts
│   └── reports.test.ts
├── package.json
├── tsconfig.json
└── jest.config.ts
```

## Getting Started

### Prerequisites

- Node.js 20.x or later
- PostgreSQL database
- npm or yarn

### Installation

1. Install dependencies:

```bash
npm install
```

2. Set up environment variables:

```bash
cp .env.example .env
```

Edit `.env` and add your database URL:

```
DATABASE_URL=postgresql://user:password@localhost:5432/ironforge
PORT=3000
NODE_ENV=development
API_AUTH_TOKEN=replace-with-a-strong-token
```

Production deployments must also set:

```
CORS_ALLOWED_ORIGINS=https://app.example.com,https://admin.example.com
```

3. Generate Prisma Client:

```bash
npm run generate
```

4. Run database migrations:

```bash
npm run migrate
```

### Development

Start the development server with auto-reload:

```bash
npm run dev
```

The server will start at `http://localhost:3000`.

### Testing

Run all tests:

```bash
npm test
```

Run tests in watch mode:

```bash
npm run test:watch
```

### Building

Build for production:

```bash
npm run build
```

Start production server:

```bash
npm run start
```

## API Documentation

### Base URL

```
http://localhost:3000
```

### Authentication

All protected endpoints require:

```
Authorization: Bearer <API_AUTH_TOKEN>
```

Optional (recommended for stable user/device mapping):

```
X-Device-ID: your-device-identifier
```

### Endpoints

#### Health Check

```http
GET /health
```

**Response:**

```json
{
  "status": "ok",
  "version": "1.0.0",
  "timestamp": "2026-02-11T12:34:56.789Z"
}
```

#### Create Share Link

```http
POST /api/v1/share-links
Authorization: Bearer <API_AUTH_TOKEN>
X-Device-ID: device-123
Content-Type: application/json
```

**Request Body:**

```json
{
  "payload": {
    "workoutName": "Morning Workout",
    "date": "2026-02-11T08:00:00Z",
    "duration": 3600,
    "exercises": [
      {
        "name": "Bench Press",
        "sets": [
          {
            "reps": 10,
            "weight": 100,
            "unit": "kg",
            "completed": true
          }
        ],
        "notes": "Felt strong today"
      }
    ],
    "notes": "Great workout!"
  },
  "expiresInDays": 7
}
```

**Response (201):**

```json
{
  "id": "abc123xyz789",
  "expiresAt": "2026-02-18T08:00:00Z",
  "url": "/api/v1/share-links/abc123xyz789"
}
```

#### Resolve Share Link

```http
GET /api/v1/share-links/:id
```

**Response (200):**

```json
{
  "payload": {
    "workoutName": "Morning Workout",
    "date": "2026-02-11T08:00:00Z",
    "duration": 3600,
    "exercises": [...]
  },
  "createdAt": "2026-02-11T08:00:00Z"
}
```

#### Set Report Preferences

```http
POST /api/v1/report-preferences
Authorization: Bearer <API_AUTH_TOKEN>
X-Device-ID: device-123
Content-Type: application/json
```

**Request Body:**

```json
{
  "email": "user@example.com",
  "frequency": "weekly"
}
```

**Response (200):**

```json
{
  "id": "uuid",
  "email": "user@example.com",
  "frequency": "weekly",
  "createdAt": "2026-02-11T08:00:00Z",
  "updatedAt": "2026-02-11T08:00:00Z"
}
```

#### Get Report Preferences

```http
GET /api/v1/report-preferences
Authorization: Bearer <API_AUTH_TOKEN>
X-Device-ID: device-123
```

**Response (200):**

```json
{
  "id": "uuid",
  "email": "user@example.com",
  "frequency": "weekly",
  "createdAt": "2026-02-11T08:00:00Z",
  "updatedAt": "2026-02-11T08:00:00Z"
}
```

#### Generate Report

```http
POST /api/v1/reports/generate
Authorization: Bearer <API_AUTH_TOKEN>
X-Device-ID: device-123
Content-Type: application/json
```

**Request Body:**

```json
{
  "type": "weekly"
}
```

**Response (202):**

```json
{
  "jobId": "job123xyz",
  "status": "queued",
  "message": "weekly report generation queued"
}
```

## Database Schema

### User

- `id`: UUID (primary key)
- `deviceId`: String (unique)
- `appleUserId`: String (optional, unique)
- `createdAt`: DateTime
- `updatedAt`: DateTime

### SharedWorkout

- `id`: String (nanoid, primary key)
- `userId`: UUID (foreign key)
- `payload`: JSON (workout data)
- `expiresAt`: DateTime
- `createdAt`: DateTime

### ReportPreference

- `id`: UUID (primary key)
- `userId`: UUID (foreign key, unique)
- `email`: String
- `frequency`: Enum (weekly, monthly, both, none)
- `createdAt`: DateTime
- `updatedAt`: DateTime

## Deployment

See [REPLIT_DEPLOY.md](../docs/REPLIT_DEPLOY.md) for detailed deployment instructions.

### Quick Deploy to Replit

1. Import this repository to Replit
2. Set `DATABASE_URL` in Secrets
3. Run migrations: `npm run migrate`
4. Deploy!

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## License

MIT
