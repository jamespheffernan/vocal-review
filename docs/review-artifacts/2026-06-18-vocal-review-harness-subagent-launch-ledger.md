# Vocal Review Harness Subagent Launch Ledger

Date: 2026-06-18

## Active Agents

| Lane | Agent | Agent ID | Ownership |
| --- | --- | --- | --- |
| Older successful session corpus | Mendel | `019edc8e-889d-77c3-aedb-d04e0753d503` | New P0 fixture files under `Fixtures/golden-opsets/`; append-only fixture docs. |
| Final-state assertion retrofit | Turing | `019edc8e-8cbe-7200-9ea0-e8df64f98494` | `expectedSnapshot` assertions in selected existing fixture files; focused replay tests if needed. |
| Repeat-trial model matrices | Carver | `019edc8e-8ee9-72f2-8464-4a3e364520ca` | New matrix configs and reports under `docs/coach/eval-local/` and `docs/review-artifacts/`. |
| Gate dashboard artifact | Banach | `019edc8f-43ff-78d3-976f-3fd0f16f5509` | Dashboard/report artifacts under `docs/review-artifacts/`; optional reporting script. |
| Stage A regression sentinel | Pasteur | `019edc8f-485d-7a52-b96f-47a6797f9b57` | Stage A matrix configs, script or README docs, and threshold wrapper if needed. |

## Coordination Notes

- The corpus lane owns new fixtures only, so it should not collide with the snapshot lane's edits to existing fixtures.
- The snapshot lane can touch `VocalReviewCoreTests/GoldenReplayTests.swift` only for focused final-state scorer coverage.
- Matrix and dashboard lanes should write new artifacts rather than editing production Swift.
- Stage A sentinel should prefer a script or eval README before touching `VocalReviewReplay.swift`.
- Integration should wait for handoffs, inspect diffs file by file, then run full Xcode tests and offline all-golden replay.

## Closed Stale Agents

The previous completed agents `Herschel`, `Euler`, and `Nietzsche` were closed to free subagent slots before launching the dashboard and Stage A lanes.
