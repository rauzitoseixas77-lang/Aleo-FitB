#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DESTINATION="${IOS_DESTINATION:-platform=iOS Simulator,name=iPhone 16}"

echo "==> Backend checks"
cd "$ROOT_DIR/backend"
npm run lint
npm run test:ci
npm run build

echo "==> iOS unit tests"
cd "$ROOT_DIR"

if ! xcrun simctl list devices available >/dev/null 2>&1; then
  echo "iOS simulator service is unavailable on this machine."
  echo "Run the iOS gate in CI or on a host with working CoreSimulator."
  exit 1
fi

xcodebuild \
  -project Aleo-FitB.xcodeproj \
  -scheme Aleo-FitB \
  -destination "$IOS_DESTINATION" \
  CODE_SIGNING_ALLOWED=NO \
  -parallel-testing-enabled NO \
  -only-testing:Aleo-FitBTests \
  test

echo "==> Perf baseline (optional)"
echo "Run manually after backend server is up: cd backend && npm run perf:baseline"

echo "Preflight completed."
