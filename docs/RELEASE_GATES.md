# Release Gates

Required environment for full backend gate execution:

- `DATABASE_URL`
- `API_AUTH_TOKEN` (or `API_AUTH_TOKENS`)
- `CORS_ALLOWED_ORIGINS` (production)

## Required iOS checks

1. `xcodebuild -project Aleo-FitB.xcodeproj -scheme Aleo-FitB -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO -parallel-testing-enabled NO -only-testing:Aleo-FitBTests test`
2. `xcodebuild -project Aleo-FitB.xcodeproj -scheme Aleo-FitB -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO build`

## Required backend checks

1. `cd backend && npm run lint`
2. `cd backend && npm run test:ci`
3. `cd backend && npm run build`
4. `cd backend && npm run perf:baseline`

Production backend gate (must execute DB-backed suites):

1. `cd backend && DATABASE_URL=... npx prisma db push`
2. `cd backend && DATABASE_URL=... npm run test:ci:db`

CI workflow: `.github/workflows/release-gates.yml`

Local helper script: `scripts/deploy-preflight.sh`
