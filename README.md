# IronForge

Personalized strength training iOS app with workout generation, recovery/body mapping, exercise libraries, and progression analytics.

## Stack

- iOS: SwiftUI + SwiftData
- Backend: Fastify + TypeScript + Prisma + PostgreSQL
- Tests: Swift Testing/XCTest + Jest

## Repository Layout

```text
.
├── Aleo-FitB/                 # iOS app source
├── Aleo-FitB.xcodeproj
├── Aleo-FitBTests/
├── Aleo-FitBUITests/
├── backend/                   # API server
├── docs/
└── .github/workflows/
```

## Local Development

### iOS

```bash
open Aleo-FitB.xcodeproj
```

### Backend

```bash
cd backend
npm install
cp .env.example .env
npx prisma generate
npx prisma migrate dev
npm run dev
```

## Required Backend Environment

- `DATABASE_URL`
- `API_AUTH_TOKEN` (or `API_AUTH_TOKENS`)
- `CORS_ALLOWED_ORIGINS` (required in production)

## Release Gates

See `docs/RELEASE_GATES.md`.

Primary commands:

```bash
# iOS unit tests
xcodebuild -project Aleo-FitB.xcodeproj -scheme Aleo-FitB -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO -parallel-testing-enabled NO -only-testing:Aleo-FitBTests test

# backend
cd backend && npm run lint
cd backend && npm run test:ci
cd backend && DATABASE_URL=... npx prisma db push
cd backend && DATABASE_URL=... npm run test:ci:db
cd backend && npm run build
cd backend && npm run perf:baseline
```

## Deployment

- Backend deployment guide: `docs/REPLIT_DEPLOY.md`
- CI release gates workflow: `.github/workflows/release-gates.yml`

## Orchestrated Update

This README update was created via the local OpenClaw orchestrator workflow.

