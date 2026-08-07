# U10 Confirmation Contract Acceptance

Date: 2026-06-22

Plan: `docs/plans/2026-06-22-confirmation-contract-rebuild-plan.md`, U10.

## Runtime Under Acceptance

- Runtime profile: `hosted-openrouter`, defined in `PithBackend/Runtime/RuntimeProfile.swift:266`.
- Provider: OpenRouter, wired by `PithBackend/Providers/BrainProviderFactory.swift:58`.
- Spoken model: `google/gemma-4-31b-it`, from `RuntimeProfile.hostedOpenRouter` (`RuntimeProfile.swift:269`).
- Edit model: `google/gemma-4-31b-it`, from `RuntimeProfile.hostedOpenRouter` (`RuntimeProfile.swift:274`).
- Prompt version: `coach-system-prompt-v5`, runtime default (`RuntimeProfile.swift:24`).
- Schema version: `submit-turn-v1`, runtime default (`RuntimeProfile.swift:25`).
- Runtime provider timeout: 45 seconds, runtime default (`RuntimeProfile.swift:26`).
- Deterministic policy mode: `.disabled`, runtime default (`RuntimeProfile.swift:28`).
- OpenRouter edit request policy for the hosted acceptance row: `strict-exclude-reasoning`, the factory default when no eval override is supplied (`OpenRouterRequestPolicy.swift:18`).

Hosted acceptance input:

- `docs/review-artifacts/2026-06-22-u10-hosted-acceptance-matrix.json`
- One hosted row only: spoken `google/gemma-4-31b-it`, edit `google/gemma-4-31b-it`, policy `strict-exclude-reasoning`, one trial, Stage A fixture.

## Reachability Gate

Commands:

```bash
rg -n "containsAny\(|containsAnyNormalizedPhrase\(|containsNormalizedPhrase\(|\.contains\(|hasPrefix\(|approvals: Set|declines: Set|direct\.contains" PithCore/Engine/ReviewEngine.swift
rg -n "handlePendingConfirmation|barePendingConfirmationDecision|normalizedBareAuthorizationText|handleCommitGateVoiceDecision|bareCommitGateVoiceDecision|deterministicPolicyMode == \.enabled|resolveModelOwnedEdits|OperationNormalizer.normalizeWithSummary|validationIssues\(|applyNormalization: appliesProposalNormalization|let proposal = applyNormalization|normalizedProposal\(|OperationPolicy.validate\(" PithCore/Engine/ReviewEngine.swift PithCore/Operations/OperationPolicy.swift PithCore/Operations/OperationNormalizer.swift
```

The first grep found 188 text, collection, and prefix matches in `ReviewEngine.swift`. I inspected every raw-utterance phrase-list family by call path, then cross-checked the production `.disabled` path with the second grep.

Production `.disabled` pending-confirmation path:

- `submitText` calls `handlePendingConfirmation` first (`ReviewEngine.swift:252`).
- `handlePendingConfirmation` only calls `barePendingConfirmationDecision`; unresolved utterances return nil and continue to the model path (`ReviewEngine.swift:594`).
- `barePendingConfirmationDecision` requires exactly one pending row and checks exact set membership on the fully normalized utterance. The pending grammar is exactly approvals `{"yes"}` and declines `{"no"}` (`ReviewEngine.swift:794`).
- `normalizedBareAuthorizationText` only strips trailing punctuation through `CharacterSet.punctuationCharacters.contains(last)` and whitespace-normalizes the whole utterance (`ReviewEngine.swift:818`). This is character-class cleanup, not phrase matching.
- When the bare `{yes}/{no}` helper returns nil, `.disabled` routes through `resolveModelOwnedEdits` (`ReviewEngine.swift:319`), `OperationNormalizer.normalizeWithSummary` (`ReviewEngine.swift:1447`), and `OperationPolicy.validate` (`ReviewEngine.swift:1571`).
- In `.disabled`, `appliesProposalNormalization = false` (`ReviewEngine.swift:330`), and `apply` only calls `normalizedProposal` when `applyNormalization` is true (`ReviewEngine.swift:4225`). The legacy phrase helpers under `normalizedProposal` are therefore not reachable from the production `.disabled` model-owned apply path.

Phrase-family inspection:

| Family | Lines | Reachable from production `.disabled` pending-confirmation path? | Evidence |
| --- | ---: | --- | --- |
| Pending bare auth | `794-828` | Yes, allowed | Exact `Set.contains(normalized)` against `{"yes"}` and `{"no"}` only; no substring matching. |
| Commit gate exact auth | `1037-1068` | Not a pending-confirmation path; allowed final commit path | `handleCommitGateVoiceDecision` is called after pending confirmation, and only stage commit gate reaches commit authorization. `.disabled` uses `bareCommitGateVoiceDecision`, an exact set grammar. |
| Commit gate rich helper | `960-1034` | No for `.disabled` | `handleCommitGateVoiceDecision` selects `commitGateVoiceDecision` only when `deterministicPolicyMode == .enabled`; `.disabled` selects the bare helper (`ReviewEngine.swift:706`). |
| Fallback flow phrases | `573-591` | No for `.disabled` | `fallbackSpokenTurn` returns `.stay` unless deterministic policy is enabled (`ReviewEngine.swift:573`). |
| Retraction and replacement phrases | `830-958`, `4708-4952` | No for `.disabled` | They are reached through deterministic helpers or `normalizedProposal`; `.disabled` sets `applyNormalization = false` before `apply`. |
| Deterministic project/inbox/Someday helpers | `1710-3831`, including Someday routing around `3604-3670` | No for `.disabled` | `submitText` enters deterministic preflight and post-brain policy only behind `deterministicPolicyMode == .enabled` (`ReviewEngine.swift:276`, `ReviewEngine.swift:299`). |
| Classification/reference phrase tables | `5669-5811` | No for `.disabled` pending confirmation | These belong to deterministic classification/reference helpers and are not called by `resolveModelOwnedEdits`. |

Conclusion: no `containsAny`, `containsAnyNormalizedPhrase`, `containsNormalizedPhrase`, substring `.contains`, or prefix phrase interpretation is reachable from the production `.disabled` pending-confirmation path. The only reachable pending helper is the exact normalized `{yes}/{no}` bare-authorization grammar. The commit-gate grammar remains separate.

## Acceptance Checklist

| U10 requirement | Evidence |
| --- | --- |
| No rich utterance intent in Swift fast paths. | `handlePendingConfirmation` calls only `barePendingConfirmationDecision` and otherwise returns nil to the model (`ReviewEngine.swift:594`). Rich confirmation turns are covered by model-owned tests such as `testAlreadySaidYesDuringPendingProjectStatusUsesModelConfirmPending` (`PithCoreTests/ReviewEngineTests.swift:1929`), `testDropItDuringPendingProjectConfirmationTargetsProjectStatusNotTask` (`ReviewEngineTests.swift:2313`), `testRichPendingProjectDropUsesModelSelectedPendingProjectRef` (`ReviewEngineTests.swift:2380`), and `testProjectCorrectionDoesNotConfirmPendingTaskDrop` (`ReviewEngineTests.swift:2924`). |
| Documented exact bare-authorization grammar, with no substring matching. | Pending grammar is exactly `{"yes"}` and `{"no"}` (`ReviewEngine.swift:794`). The grep gate above confirms the only pending match is exact `Set.contains(normalized)`, with punctuation stripping only. |
| Pending-confirmation behavior expressed through schema and policy. | OpenRouter schema exposes `confirmPending` and `declinePending` only when pending rows exist and restricts target refs to pending rows (`PithTests/OpenRouterCoachBrainTests.swift:117`, `:133`, `:149`). OpenAI Responses flat schema exposes the operations but relies on policy validation (`PithTests/OpenAIResponsesBrainTests.swift:39`). |
| Pending-confirmation validation uses ledger-derived source of truth, not model-visible context alone. | `TurnContextEnvelope` derives ledger pending confirmations from staged rows (`PithCoreTests/SubmitTurnSchemaTests.swift:90`). `OperationPolicy.validate` checks `context.ledgerPendingConfirmation(ref:)` (`PithCore/Operations/OperationPolicy.swift:79`). `testPendingConfirmationValidationIgnoresSpoofedModelContextRows` proves spoofed model-visible pending rows cannot authorize a staged row (`PithCoreTests/OperationPolicyTests.swift:94`). |
| Provider schema limits documented and covered by policy tests. | OpenAI Responses flat schema test shows schema cannot encode pending-ref-specific constraints (`OpenAIResponsesBrainTests.swift:39`). `testFlatResponsesDecodedSpoofedPendingRefFailsPolicyValidation` decodes a spoofed `confirmPending` target from the Responses output shape and proves `OperationPolicy` rejects it (`OpenAIResponsesBrainTests.swift:76`). |
| Failed mixed pending-confirmation batches leave the session ledger unchanged through validation and repair. | `resolveModelOwnedEdits` validates the full normalized batch before mutation and requests one repair on validation issues (`ReviewEngine.swift:1442`, `ReviewEngine.swift:1560`). U9 bug-reproduction tests cover the mixed failure modes: `testAlreadySaidYesDuringPendingProjectStatusUsesModelConfirmPending`, `testRichPendingProjectDropUsesModelSelectedPendingProjectRef`, `testDropItDuringPendingProjectConfirmationTargetsProjectStatusNotTask`, and `testProjectCorrectionDoesNotConfirmPendingTaskDrop`. |
| Pending-confirmation operations and final commit authorization stay separate in code, tests, and proof artifacts. | Pending operations are illegal at the commit gate (`OperationPolicy.swift:32`, `PithCoreTests/OperationPolicyTests.swift:127`). Commit voice authorization is handled after pending confirmation and uses a separate helper (`ReviewEngine.swift:262`, `ReviewEngine.swift:706`). The no-write commit-gate proof is `testPendingConfirmationCanReachCommitGateWithoutCallingApplierBeforeCommitApproval` (`PithBackendTests/FullSessionDryRunTests.swift:38`). |
| No unresolved pending rows tied to stale focus-local refs. | U7 source-focus identity is covered by `testAcceptingProjectClosingConfirmationKeepsFocusPinnedWithUnrelatedPendingTaskRemaining` (`ReviewEngineTests.swift:3467`), `testAcceptingProjectSomedayConfirmationKeepsFocusPinnedWithUnrelatedPendingTaskRemaining` (`ReviewEngineTests.swift:3532`), and `testAcceptingProjectClosingConfirmationAdvancesWithOnlyRemainingProjectSomedayPending` (`ReviewEngineTests.swift:3596`). |
| No stale staged-project wiring across inbox items. | `OperationNormalizer` only wires an untargeted follow-up to a staged project shell when source focus identity matches. Tests: `testTargetsExistingStagedProjectShellForUntargetedFollowupAction` (`PithCoreTests/OperationNormalizerTests.swift:88`), `testDoesNotWireUntargetedFollowupActionToStagedProjectFromDifferentInboxItem` (`OperationNormalizerTests.swift:125`), and `testDoesNotWireUntargetedFollowupActionToStagedProjectWithDifferentSourceFocusKind` (`OperationNormalizerTests.swift:162`). |
| Grep/code-inspection gate proves raw-utterance phrase lists are not reachable from production `.disabled` pending-confirmation path. | See "Reachability Gate" above. |
| Clean focused test suite. | Build passed. `PithCoreTests` passed 290/0. `PithTests` passed 106/0 with one expected live OmniFocus skip. `PithBackendTests` passed 21/0. Offline Stage A passed. |
| One real or hosted proof run reaches commit gate without external writes before approval. | Offline R11 proof: `testPendingConfirmationCanReachCommitGateWithoutCallingApplierBeforeCommitApproval` stages a pending Someday move, confirms it, advances to stage commit gate, and asserts spy applier count remains zero until `commitStage()` (`PithBackendTests/FullSessionDryRunTests.swift:38`). The single hosted U10 acceptance row failed; see "Hosted Failure Triage" below. |

## Items To Review Closure

- Explicit `confirmPending` and `declinePending` operations are used; no prose or boolean confirmation shapes are accepted by policy.
- Pending confirmation uses one operation per staged ref; there is no array confirm field.
- Bare pending authorization is local, exact-match only, and multiple pending rows route to the model because `barePendingConfirmationDecision` requires `pendingOperations.count == 1`.
- Pending refs validate against the session ledger via `ledgerPendingConfirmation`, and OpenAI flat-schema spoofing is rejected by policy.
- Destructive replacements are new pending rows; tests cover decline-plus-counter replacements without auto-confirming prior pending rows.
- Full mixed batches validate before mutation through `validationIssues`.
- `confirmPending` and `declinePending` are illegal at the commit gate; final commit approval is a separate voice path.
- Focus stays pinned while ordinary pending confirmations remain; the project-scoped Someday same-turn advance carve-out is locked by tests.
- Row state and source focus identity are present in pending-confirmation context.
- Production contract tests run under `deterministicPolicyMode == .disabled`; deterministic fixture parity is separate.
- Provider-specific schema proof exists for OpenRouter strict schema and OpenAI Responses flat schema.

## Verification Commands

```bash
xcodebuild -project Pith.xcodeproj -scheme Pith -configuration Debug -destination 'platform=macOS' build
xcodebuild -project Pith.xcodeproj -scheme Pith -destination 'platform=macOS' test -only-testing:PithCoreTests
xcodebuild -project Pith.xcodeproj -scheme Pith -destination 'platform=macOS' test -only-testing:PithTests
xcodebuild -project Pith.xcodeproj -scheme Pith -destination 'platform=macOS' test -only-testing:PithBackendTests
scripts/run-pre-release-gates.sh
python3 scripts/run-stage-a-sentinel.py --mode hosted --matrix docs/review-artifacts/2026-06-22-u10-hosted-acceptance-matrix.json --timeout-seconds 900
```

## Results

- Build: pass.
- `PithCoreTests`: pass, 290 tests, 0 failures.
- `PithTests`: pass, 106 tests, 0 failures, 1 expected live OmniFocus skip.
- `PithBackendTests`: pass, 21 tests, 0 failures.
- Offline Stage A gate: pass.
- Offline Stage A artifacts:
  - `docs/review-artifacts/2026-06-22T17-16-07Z-stage-a-sentinel-offline.json`
  - `docs/review-artifacts/2026-06-22T17-16-07Z-stage-a-sentinel-offline.md`
- Hosted Stage A acceptance: fail.
- Hosted Stage A artifacts:
  - `docs/review-artifacts/2026-06-22T17-16-12Z-stage-a-sentinel-hosted.json`
  - `docs/review-artifacts/2026-06-22T17-16-12Z-stage-a-sentinel-hosted.md`

## Hosted Failure Triage

Command:

```bash
python3 scripts/run-stage-a-sentinel.py --mode hosted --matrix docs/review-artifacts/2026-06-22-u10-hosted-acceptance-matrix.json --timeout-seconds 900
```

Result:

```text
FAIL Stage A sentinel: google/gemma-4-31b-it trial 1 failed provider, finalState, semantic
JSON: docs/review-artifacts/2026-06-22T17-16-12Z-stage-a-sentinel-hosted.json
Markdown: docs/review-artifacts/2026-06-22T17-16-12Z-stage-a-sentinel-hosted.md
```

The hosted run used `profileID=hosted-openrouter`, spoken model `google/gemma-4-31b-it`, edit model `google/gemma-4-31b-it`, policy `strict-exclude-reasoning`, and deterministic policy mode `disabled`.

The hosted wrapper exited nonzero because the one hosted row failed:

```text
matrix-fixture | google/gemma-4-31b-it | strict-exclude-reasoning | trial=1 | fixture=stage-a-project-walk | exact=0/3 | semantic=FAIL 0/3 | errors=1 | planner=1/2 | finalStateFailures=2 | recall=0.50 | precision=0.50 | args=0.67 | targets=0.50 | elapsed=92.8s | cost=n/a | providerTimeout
```

Failure details:

- Turn 1, utterance `Call the installed app from Applications and mark the first coach reply check done`: provider calls were clean, but the model returned `addNote` plus `markTaskDone`; expected `createNextAction` plus `markTaskDone`.
- Turn 2, utterance `No, scratch that`: provider timeout at the runtime 45 second timeout, so no operations were staged; expected `retract`.
- Turn 3, utterance `Put Pith installed-app trust repair on hold until spring`: provider calls were clean and operations were `setProjectStatus` plus `setDeferDate`, but final state failed because the stale turn-1 staged operation was still active after the turn-2 timeout.

No alternate model, policy, timeout, or matrix was run after this failure.
