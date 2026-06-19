#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="$ROOT_DIR/VocalReview.xcodeproj"
SCHEME="VocalReview"
DESTINATION="platform=macOS"

usage() {
  cat <<'USAGE'
Usage:
  scripts/run-omni-operation-suite.sh          Run fast OmniFocus adapter contract tests only.
  scripts/run-omni-operation-suite.sh --live   Run fast tests plus live sacrificial OmniFocus write/read/cleanup tests.
USAGE
}

RUN_LIVE=0
LIVE_TMPDIR="$(getconf DARWIN_USER_TEMP_DIR 2>/dev/null || printf '%s\n' "${TMPDIR:-/tmp}")"
LIVE_FLAG="${LIVE_TMPDIR%/}/vocal-review-live-omni-tests.enabled"
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  usage
  exit 0
elif [[ "${1:-}" == "--live" ]]; then
  RUN_LIVE=1
elif [[ $# -gt 0 ]]; then
  usage >&2
  exit 2
fi

cd "$ROOT_DIR"

xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -destination "$DESTINATION" \
  -only-testing:VocalReviewTests/OmniFocusAutomationContractTests \
  test

if [[ "$RUN_LIVE" == "1" ]]; then
  BENCHMARK_PATH="$ROOT_DIR/docs/review-artifacts/omnifocus-write-benchmark.json"
  mkdir -p "$(dirname "$BENCHMARK_PATH")"
  touch "$LIVE_FLAG"
  trap 'rm -f "$LIVE_FLAG"' EXIT
  VOCAL_REVIEW_LIVE_OMNI_TESTS=1 VOCAL_REVIEW_OMNI_BENCHMARK_PATH="$BENCHMARK_PATH" xcodebuild \
    -project "$PROJECT" \
    -scheme "$SCHEME" \
    -destination "$DESTINATION" \
    -only-testing:VocalReviewTests/LiveOmniFocusOperationSuiteTests \
    test
fi
