#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

xcodebuild -project VocalReview.xcodeproj -scheme VocalReviewReplay -configuration Debug build

REPLAY_BIN="${VOCAL_REVIEW_REPLAY_BIN:-}"
if [[ -z "$REPLAY_BIN" ]]; then
  REPLAY_BIN="$(ls -t "$HOME"/Library/Developer/Xcode/DerivedData/VocalReview-*/Build/Products/Debug/VocalReviewReplay 2>/dev/null | head -1)"
fi

if [[ -z "$REPLAY_BIN" || ! -x "$REPLAY_BIN" ]]; then
  echo "VocalReviewReplay binary not found after build." >&2
  exit 2
fi

python3 scripts/run-stage-a-sentinel.py --mode offline --replay-binary "$REPLAY_BIN"

python3 scripts/run-hosted-quality-gate.py --replay-binary "$REPLAY_BIN"
