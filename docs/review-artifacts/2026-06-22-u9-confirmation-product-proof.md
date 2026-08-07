# U9 Confirmation Contract Product Proof

Date: 2026-06-22

Base commit before U9: `210d8ba`

U9 scope:

- Run product-level proof for the rebuilt pending-confirmation contract.
- Keep hosted evals off until U10.
- Preserve model-owned `confirmPending` / `declinePending` intent.
- Keep pending-confirmation bare authorization at exactly normalized `yes` / `no`.

## Result

U9 passed after one fixture repair.

The first offline `all-golden` run failed one stale opset: `Fixtures/golden-opsets/june-12-someday-route.jsonl` still expected `stay` and `focus_index: 0` for a project Someday move. That contradicted decision `6efc939` and the U7 forward-fix. I changed only that fixture expectation to `advance` and `focus_index: 1`. The rerun passed 42/42.

## Commands

| Layer | Command | Result |
| --- | --- | --- |
| Build | `xcodebuild -project Pith.xcodeproj -scheme Pith -configuration Debug -destination 'platform=macOS' build` | Passed |
| Core contracts | `xcodebuild -project Pith.xcodeproj -scheme Pith -destination 'platform=macOS' test -only-testing:PithCoreTests` | Passed, 290/0 |
| Integration/schema contracts | `xcodebuild -project Pith.xcodeproj -scheme Pith -destination 'platform=macOS' test -only-testing:PithTests` | Passed, 105/0, 1 live OmniFocus test skipped by default |
| Backend contracts | `xcodebuild -project Pith.xcodeproj -scheme Pith -destination 'platform=macOS' test -only-testing:PithBackendTests` | Passed, 21/0 |
| Backend no-write proof | `xcodebuild -project Pith.xcodeproj -scheme Pith -destination 'platform=macOS' test -only-testing:PithBackendTests/FullSessionDryRunTests/testPendingConfirmationCanReachCommitGateWithoutCallingApplierBeforeCommitApproval` | Passed, 1/0 |
| Replay corpus | `/Users/jamesheffernan/Library/Developer/Xcode/DerivedData/Pith-ahmbxlfxuxfqkyafmwykknowcegv/Build/Products/Debug/PithReplay all-golden --profile fixture-offline` | Passed 42/42 |
| Offline gate | `scripts/run-pre-release-gates.sh` | Passed |
| Static reachability | `rg -n 'replacementInstructionConfirmedRefs|replacementInstructionTargetsDifferentKind|explicitConfirmationRefs|scopedConfirmationOperations|utteranceTargets[A-Za-z]*|referencesPriorPositiveConfirmation|priorPositiveConfirmationTargetsDifferentKind' PithCore/Engine/ReviewEngine.swift` | No matches |

Stage A artifacts:

- `docs/review-artifacts/2026-06-22T17-03-57Z-stage-a-sentinel-offline.json`
- `docs/review-artifacts/2026-06-22T17-03-57Z-stage-a-sentinel-offline.md`

## Runtime

Offline replay used `fixture-offline`.

`all-golden` reported this exact stdout:

```text
all-golden-smoke | profile=fixture-offline | role=orchestration-smoke | deterministicPolicyMode=profile-default | exact=42/42 | semantic=PASS 42/42 | errors=0 | planner=42/42 | finalStateFailures=0 | recall=1.00 | precision=1.00 | args=1.00 | targets=1.00 | elapsed=0.1s | cost=n/a
```

The manifest has 43 turns. The fixture-offline run executes 42 turns because one held-out hosted-only manifest fixture is excluded at runtime. `RuntimeProfileTests.testFixtureOfflineRunsCommittedGoldenCorpus` asserts `totalTurns == 42`, `hostedOnlyFixtures.count == 1`, `hostedOnlyFixtures.allSatisfy(\.heldOut)`, and `hostedTotalTurns == 43`.

Hosted dry run: skipped by instruction. U10 owns hosted evals.

## No-Write Commit-Gate Proof

`FullSessionDryRunTests.testPendingConfirmationCanReachCommitGateWithoutCallingApplierBeforeCommitApproval` supplies the missing U9 step-9 R11 proof offline.

The test runs the real `InProcessReviewBackend` with the fixture brain and a recording `CommitCoordinator` applier. It starts a real review session, submits `Put this on the Someday Maybe list.`, and observes a pending `moveToSomeday` confirmation. It then submits exact `yes`, advances the review with ordinary review turns until `stageCommitGate`, declines commit once, and submits a commit approval utterance.

The recording applier stays at `applyCount() == 0` after the pending row is staged, after the pending row is confirmed, after each review advance, at the commit gate, after commit decline, and after the commit approval utterance. The applier runs only when the test explicitly calls `backend.commitStage()`. The applied operations all use the `Preview` sink. The session ledger also proves `commit.operation.applyStarted` appears after `commit.voiceApproval.requested`, with no apply event before or through the approval event.

## Static Reachability

Production pending confirmation enters `ReviewEngine.submitText` at `PithCore/Engine/ReviewEngine.swift:262`, before commit-gate handling and model routing.

`handlePendingConfirmation` starts at `ReviewEngine.swift:594`. It is gated by:

- `session.stage != .stageCommitGate`
- `session.subStep == .confirming`
- at least one staged row in `.pendingConfirmation`

It calls `barePendingConfirmationDecision` at `ReviewEngine.swift:602`. If that helper returns `nil`, `handlePendingConfirmation` logs `confirmation.unresolved` and returns `nil`, so the turn reaches model routing.

In production `.disabled` mode, `submitText` skips deterministic phrase policy and calls `resolveModelOwnedEdits` at `ReviewEngine.swift:319`.

The bare helper starts at `ReviewEngine.swift:794`. It:

- requires exactly one pending row
- normalizes the whole utterance
- accepts only `approvals = {"yes"}`
- declines only `declines = {"no"}`
- uses exact set membership

`normalizedBareAuthorizationText` starts at `ReviewEngine.swift:818`. It lowercases, trims whitespace, strips trailing punctuation, and joins whitespace. It does not perform substring matching or phrase detection.

The separate commit gate calls `bareCommitGateVoiceDecision` at `ReviewEngine.swift:712` and defines it at `ReviewEngine.swift:1037`. U9 did not change that path.

## Schema Evidence

`PithTests` passed provider schema coverage:

- `OpenAIResponsesBrainTests.testFlatResponsesSchemaReliesOnContextAndPolicyForPendingConfirmationSafety`
- `OpenRouterCoachBrainTests.testEditRequestHidesPendingConfirmationOperationsWhenNoPendingRowsExist`
- `OpenRouterCoachBrainTests.testEditRequestExposesPendingConfirmationOperationsWhenPendingRowsExist`
- `OpenRouterCoachBrainTests.testEditRequestRestrictsPendingConfirmationTargetsToPendingStagedRefs`
- `OpenRouterCoachBrainTests.testEditRequestDerivesPendingConfirmationTargetsFromStagedLedger`

These tests prove provider-specific schema behavior for `confirmPending` and `declinePending`: OpenRouter constrains pending operations and targets in schema, while OpenAI's flat Responses schema carries the operation vocabulary and relies on context plus `OperationPolicy` for the pending-ref constraint.

## Ledger And Gate Evidence

`PithCoreTests` passed the ledger and gate contracts:

- `ReviewEngineTests.testAlreadySaidYesDuringPendingProjectStatusUsesModelConfirmPending`
- `ReviewEngineTests.testRichPendingProjectDropUsesModelSelectedPendingProjectRef`
- `ReviewEngineTests.testDropItDuringPendingProjectConfirmationTargetsProjectStatusNotTask`
- `ReviewEngineTests.testProjectCorrectionDoesNotConfirmPendingTaskDrop`
- `ReviewEngineTests.testModelOwnedPendingConfirmationCorrectionDoesNotPromotePendingDrop`
- `ReviewEngineTests.testModelOwnedMixedPendingBatchWaitsForValidRepairBeforeMutatingLedger`
- `ReviewEngineTests.testModelOwnedFailedMixedPendingRepairLeavesLedgerUnchanged`
- `ReviewEngineTests.testCommitGateApprovalCannotResolvePendingConfirmationRow`
- `ReviewEngineTests.testModelOwnedConfirmPendingAtCommitGateFailsPolicyWithoutCommitRequest`
- `ReviewEngineTests.testModelOwnedBareYesPromotesPendingConfirmationWithoutBrainRoundTrip`
- `ReviewEngineTests.testModelOwnedBareNoRetractsPendingConfirmationWithoutBrainRoundTrip`
- `ReviewEngineTests.testAcceptingProjectClosingConfirmationKeepsFocusPinnedWithUnrelatedPendingTaskRemaining` at current line 3467
- `ReviewEngineTests.testAcceptingProjectSomedayConfirmationKeepsFocusPinnedWithUnrelatedPendingTaskRemaining` at current line 3532
- `ReviewEngineTests.testAcceptingProjectClosingConfirmationAdvancesWithOnlyRemainingProjectSomedayPending`
- `GoldenReplayTests.testGoldenReplayRunnerAppliesDeterministicSomedayPolicyAndAdvance`
- `OperationNormalizerTests.testPendingConfirmationOperationsPassThroughWithoutDefaultTargeting`

The first four tests are the U9 bug-reproduction locks. The decline-and-counter proof is `testModelOwnedPendingConfirmationCorrectionDoesNotPromotePendingDrop`: it declines the pending drop and stages the replacement due-date operation in one model-owned batch. The focus-pin tests cover R9 for ordinary pending destructive rows. The Someday tests lock the project-scoped same-turn advance carve-out. The R7 normalizer test proves `confirmPending` passes through mechanically without default target inference.

The all-golden corpus now also contains model-owned pending vocabulary:

- `Fixtures/golden-opsets/june-12-drop-multiple-open-actions-confirmation.jsonl:2` asserts one `confirmPending` op per pending ref.
- `Fixtures/golden-opsets/june-09-someday-drop-correction.jsonl:2` and `:3` assert `declinePending` before destructive replacement operations.

## Known Skips

- Hosted evals: skipped until U10 by instruction.
- `PithTests.LiveOmniFocusOperationSuiteTests.testSupportedRawOmniFocusOperationsAgainstSacrificialNamespace`: skipped because `PITH_LIVE_OMNI_TESTS=1` was not set. This preserves the no-external-write boundary.
