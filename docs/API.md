# IronForge API Documentation

Version: 1.0.0
Last Updated: 2026-02-11

## Overview

The IronForge backend is built with:
- **Runtime**: Node.js + TypeScript
- **Framework**: Fastify
- **Database**: PostgreSQL with Prisma ORM
- **Deployment**: Replit

## Base URLs

| Environment | URL |
|------------|-----|
| Production | `https://ironforge-api.<replit-user>.repl.co` |
| Local Development | `http://localhost:3000` |

## Authentication

IronForge supports two authentication methods:

### 1. Device-Based Authentication (MVP)
Anonymous accounts identified by device ID. No registration required.

**Header**: `X-Device-ID: <uuid>`

```http
X-Device-ID: 550e8400-e29b-41d4-a716-446655440000
```

### 2. Bearer Token Authentication (V1 Upgrade)
Sign in with Apple token verification.

**Header**: `Authorization: Bearer <token>`

```http
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

## Rate Limiting

- **Limit**: 100 requests per minute per device
- **Response**: `429 Too Many Requests`
- **Headers**:
  - `X-RateLimit-Limit`: Maximum requests per window
  - `X-RateLimit-Remaining`: Remaining requests in current window
  - `X-RateLimit-Reset`: Unix timestamp when the limit resets

## Error Responses

All errors follow a standard format:

```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message"
  }
}
```

### Error Codes

| Code | HTTP Status | Description |
|------|-------------|-------------|
| `VALIDATION_ERROR` | 400 | Request body or parameters failed validation |
| `UNAUTHORIZED` | 401 | Missing or invalid authentication credentials |
| `NOT_FOUND` | 404 | Resource not found or expired |
| `RATE_LIMITED` | 429 | Too many requests, rate limit exceeded |
| `INTERNAL_ERROR` | 500 | Internal server error |

## Endpoints

### Health Check

#### `GET /health`

Check API health and version.

**Authentication**: None required

**Response**: `200 OK`
```json
{
  "status": "ok",
  "version": "1.0.0"
}
```

---

## Share Links

### Create Share Link

#### `POST /api/v1/share-links`

Create a shareable workout link.

**Authentication**: Required (`X-Device-ID` or `Authorization`)

**Request Body**:
```json
{
  "workout": {
    "name": "Push Day - Chest Focus",
    "exercises": [
      {
        "name": "Barbell Bench Press",
        "muscleGroups": ["chest", "triceps", "shoulders"],
        "sets": [
          {
            "type": "warmup",
            "reps": 10,
            "weight": 135,
            "weightUnit": "lb",
            "restSeconds": 60
          },
          {
            "type": "normal",
            "reps": 8,
            "weight": 185,
            "weightUnit": "lb",
            "restSeconds": 120,
            "rir": 2
          }
        ],
        "notes": "Focus on bar path and shoulder retraction"
      }
    ],
    "targetMuscles": ["chest", "triceps", "shoulders"],
    "estimatedDuration": 60,
    "difficulty": "intermediate",
    "goal": "hypertrophy"
  },
  "expiresInDays": 7
}
```

**Parameters**:
- `workout` (required): WorkoutPayload object
- `expiresInDays` (optional): Number of days until link expires (default: 7, max: 30)

**Response**: `201 Created`
```json
{
  "id": "abc123xyz",
  "url": "https://ironforge-api.<replit-user>.repl.co/api/v1/share-links/abc123xyz",
  "expiresAt": "2026-02-18T12:00:00.000Z"
}
```

**Errors**:
- `400 VALIDATION_ERROR`: Invalid workout data or expiresInDays
- `401 UNAUTHORIZED`: Missing or invalid authentication
- `429 RATE_LIMITED`: Too many requests

---

### Resolve Share Link

#### `GET /api/v1/share-links/:id`

Retrieve a shared workout by its ID.

**Authentication**: None required (public endpoint)

**Parameters**:
- `id` (path, required): Share link identifier

**Response**: `200 OK`
```json
{
  "id": "abc123xyz",
  "workout": {
    "name": "Push Day - Chest Focus",
    "exercises": [
      {
        "name": "Barbell Bench Press",
        "muscleGroups": ["chest", "triceps", "shoulders"],
        "sets": [
          {
            "type": "warmup",
            "reps": 10,
            "weight": 135,
            "weightUnit": "lb",
            "restSeconds": 60
          }
        ],
        "notes": "Focus on bar path and shoulder retraction"
      }
    ],
    "targetMuscles": ["chest", "triceps", "shoulders"],
    "estimatedDuration": 60,
    "difficulty": "intermediate",
    "goal": "hypertrophy"
  },
  "createdAt": "2026-02-11T12:00:00.000Z",
  "expiresAt": "2026-02-18T12:00:00.000Z"
}
```

**Errors**:
- `404 NOT_FOUND`: Share link not found or expired

---

## Report Preferences

### Set Report Preferences

#### `POST /api/v1/report-preferences`

Configure email report preferences for the authenticated user.

**Authentication**: Required (`X-Device-ID` or `Authorization`)

**Request Body**:
```json
{
  "email": "user@example.com",
  "frequency": "weekly"
}
```

**Parameters**:
- `email` (required): Valid email address
- `frequency` (required): One of `"weekly"`, `"monthly"`, `"both"`, `"none"`

**Response**: `200 OK`
```json
{
  "success": true
}
```

**Errors**:
- `400 VALIDATION_ERROR`: Invalid email format or frequency value
- `401 UNAUTHORIZED`: Missing or invalid authentication
- `429 RATE_LIMITED`: Too many requests

---

### Get Report Preferences

#### `GET /api/v1/report-preferences`

Retrieve current email report preferences.

**Authentication**: Required (`X-Device-ID` or `Authorization`)

**Response**: `200 OK`
```json
{
  "email": "user@example.com",
  "frequency": "weekly"
}
```

**Errors**:
- `401 UNAUTHORIZED`: Missing or invalid authentication
- `404 NOT_FOUND`: No preferences set for this user

---

## Reports

### Generate Report

#### `POST /api/v1/reports/generate`

Admin/test endpoint to manually trigger report generation.

**Authentication**: Required (Admin only)

**Request Body**:
```json
{
  "type": "weekly",
  "userId": "550e8400-e29b-41d4-a716-446655440000"
}
```

**Parameters**:
- `type` (required): One of `"weekly"` or `"monthly"`
- `userId` (optional): Specific user ID to generate report for (defaults to all users)

**Response**: `202 Accepted`
```json
{
  "jobId": "job_abc123",
  "status": "queued"
}
```

**Errors**:
- `400 VALIDATION_ERROR`: Invalid type value
- `401 UNAUTHORIZED`: Missing or invalid admin credentials
- `429 RATE_LIMITED`: Too many requests

---

## Data Models

### WorkoutPayload

Complete workout structure including exercises and metadata.

```typescript
interface WorkoutPayload {
  name: string;
  exercises: ExercisePayload[];
  targetMuscles: string[];
  estimatedDuration: number; // in minutes
  difficulty: "beginner" | "intermediate" | "advanced";
  goal: "strength" | "hypertrophy" | "endurance" | "general";
}
```

**Fields**:
- `name`: Human-readable workout name
- `exercises`: Array of exercises in this workout
- `targetMuscles`: Primary muscle groups targeted (e.g., "chest", "back", "legs")
- `estimatedDuration`: Expected completion time in minutes
- `difficulty`: Workout difficulty level
- `goal`: Training goal/focus

---

### ExercisePayload

Individual exercise within a workout.

```typescript
interface ExercisePayload {
  name: string;
  muscleGroups: string[];
  sets: SetPayload[];
  notes?: string;
  isSuperset?: boolean;
  supersetGroupId?: string;
}
```

**Fields**:
- `name`: Exercise name (e.g., "Barbell Bench Press")
- `muscleGroups`: Muscles worked (e.g., ["chest", "triceps", "shoulders"])
- `sets`: Array of sets for this exercise
- `notes`: Optional coaching cues or form notes
- `isSuperset`: Whether this exercise is part of a superset
- `supersetGroupId`: Identifier linking exercises in the same superset

---

### SetPayload

Individual set within an exercise.

```typescript
interface SetPayload {
  type: "normal" | "warmup" | "dropset" | "timed";
  reps?: number;
  weight?: number;
  weightUnit: "lb" | "kg";
  duration?: number; // in seconds
  restSeconds?: number;
  rir?: number; // Reps in Reserve (0-10)
}
```

**Fields**:
- `type`: Set type/variation
- `reps`: Number of repetitions (omit for timed sets)
- `weight`: Load/resistance (omit for bodyweight)
- `weightUnit`: Weight measurement unit
- `duration`: Time under tension for timed sets (in seconds)
- `restSeconds`: Rest period after this set
- `rir`: Reps in Reserve, indicating proximity to failure (0 = failure, 10 = very easy)

---

## Prisma Schema

Database schema for PostgreSQL using Prisma ORM.

```prisma
// This is your Prisma schema file
// Learn more: https://pris.ly/d/prisma-schema

generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

// User model for device-based and Apple sign-in authentication
model User {
  id        String   @id @default(uuid())
  deviceId  String?  @unique // For anonymous device-based auth
  appleId   String?  @unique // For Sign in with Apple
  email     String?  @unique // Optional, for reports

  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  // Relations
  sharedWorkouts   SharedWorkout[]
  reportPreference ReportPreference?

  @@index([deviceId])
  @@index([appleId])
  @@index([email])
}

// Shared workout links
model SharedWorkout {
  id        String   @id @default(cuid())
  userId    String

  // Stored as JSONB
  workout   Json

  expiresAt DateTime
  createdAt DateTime @default(now())

  // Relations
  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@index([userId])
  @@index([expiresAt])
}

// Email report preferences
model ReportPreference {
  id        String   @id @default(uuid())
  userId    String   @unique

  email     String
  frequency String   // "weekly" | "monthly" | "both" | "none"

  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  // Relations
  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@index([userId])
  @@index([email])
}
```

### Database Migrations

To create and apply migrations:

```bash
# Create a new migration
npx prisma migrate dev --name init

# Apply migrations in production
npx prisma migrate deploy

# Generate Prisma Client
npx prisma generate
```

---

## Example Usage

### Creating a Share Link (cURL)

```bash
curl -X POST https://ironforge-api.example.repl.co/api/v1/share-links \
  -H "Content-Type: application/json" \
  -H "X-Device-ID: 550e8400-e29b-41d4-a716-446655440000" \
  -d '{
    "workout": {
      "name": "Full Body Strength",
      "exercises": [
        {
          "name": "Squat",
          "muscleGroups": ["quads", "glutes"],
          "sets": [
            {
              "type": "normal",
              "reps": 5,
              "weight": 225,
              "weightUnit": "lb",
              "restSeconds": 180,
              "rir": 2
            }
          ]
        }
      ],
      "targetMuscles": ["quads", "glutes", "back"],
      "estimatedDuration": 75,
      "difficulty": "advanced",
      "goal": "strength"
    },
    "expiresInDays": 14
  }'
```

### Resolving a Share Link (cURL)

```bash
curl https://ironforge-api.example.repl.co/api/v1/share-links/abc123xyz
```

### Setting Report Preferences (cURL)

```bash
curl -X POST https://ironforge-api.example.repl.co/api/v1/report-preferences \
  -H "Content-Type: application/json" \
  -H "X-Device-ID: 550e8400-e29b-41d4-a716-446655440000" \
  -d '{
    "email": "athlete@ironforge.com",
    "frequency": "weekly"
  }'
```

---

## Versioning

The API uses URL-based versioning:
- Current version: `/api/v1/...`
- Breaking changes will increment the major version
- Non-breaking changes (new fields, endpoints) are added to existing versions

---

## Support

For issues, questions, or feature requests, please contact the IronForge development team.

**Last Updated**: 2026-02-11
**API Version**: 1.0.0
