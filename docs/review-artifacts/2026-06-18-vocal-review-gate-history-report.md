# Vocal Review Gate-History Trend Report

Generated: 2026-06-19T10:47:22Z

## Scope

Read 22 replay matrix artifacts from `docs/review-artifacts` and summarized 133 model rows.
Manifest coverage: 42 turns across 27 fixtures, including 16 held-out turns and 28 behavior tags.
An expanded all-golden artifact is present and included: 39 turns.
Largest corpus observed: 39 turns.

## Chronological Gate Trend

| Generated | Artifact | Rows | Corpus | Provider | Planner | Final-state | Flow | Voice | Semantic | Latency |
| --- | --- | ---: | ---: | --- | --- | --- | --- | --- | --- | ---: |
| 2026-06-18T15:23:15Z | `2026-06-18-openrouter-expanded-all-golden-matrix.json` | 4 | 13 | fail (12 errors) | fail (0/2 inferred rows) | unavailable | fail (16) | fail (4 rows, 0 claims) | fail (16/52) | 20.534 |
| 2026-06-18T15:57:53Z | `2026-06-18-openrouter-coding-candidate-all-golden.json` | 6 | 13 | fail (30 errors) | fail (0/2 inferred rows) | unavailable | fail (31) | fail (2 rows, 0 claims) | fail (20/78) | 16.333 |
| 2026-06-18T18:46:50Z | `2026-06-18-openrouter-deepseek-v4-fair-all-golden.json` | 2 | 13 | fail (1 error) | fail (0/1 inferred rows) | unavailable | fail (3) | pass (0 rows, 0 claims) | fail (18/26) | 11.981 |
| 2026-06-18T19:06:37Z | `2026-06-18-openrouter-gpt55-oracle-all-golden.json` | 1 | 13 | pass (0 errors) | fail (0/1 inferred rows) | unavailable | pass (0) | pass (0 rows, 0 claims) | fail (11/13) | 8.443 |
| 2026-06-18T19:10:52Z | `2026-06-18-openrouter-gpt55-post-policy-all-golden.json` | 1 | 13 | pass (0 errors) | pass (1/1 inferred rows) | unavailable | pass (0) | pass (0 rows, 0 claims) | pass (13/13) | 9.064 |
| 2026-06-18T19:18:57Z | `2026-06-18-openrouter-deepseek-v4-post-policy-all-golden.json` | 2 | 13 | fail (4 errors) | unavailable | unavailable | fail (3) | pass (0 rows, 0 claims) | fail (18/26) | 17.787 |
| 2026-06-18T19:27:58Z | `2026-06-18-openrouter-gpt55-post-preflight-all-golden.json` | 1 | 13 | pass (0 errors) | pass (1/1 inferred rows) | unavailable | pass (0) | pass (0 rows, 0 claims) | pass (13/13) | 5.479 |
| 2026-06-18T19:34:15Z | `2026-06-18-openrouter-deepseek-v4-post-preflight-all-golden.json` | 2 | 13 | fail (1 error) | fail (0/1 inferred rows) | unavailable | fail (2) | pass (0 rows, 0 claims) | fail (22/26) | 10.802 |
| 2026-06-18T19:41:43Z | `2026-06-18-openrouter-gpt55-post-completion-preflight-all-golden.json` | 1 | 13 | pass (0 errors) | pass (1/1 inferred rows) | unavailable | pass (0) | pass (0 rows, 0 claims) | pass (13/13) | 6.487 |
| 2026-06-18T19:47:17Z | `2026-06-18-openrouter-deepseek-v4-post-completion-preflight-all-golden.json` | 2 | 13 | fail (2 errors) | fail (0/1 inferred rows) | unavailable | pass (0) | pass (0 rows, 0 claims) | fail (22/26) | 12.385 |
| 2026-06-18T19:53:28Z | `2026-06-18-openrouter-gpt55-post-waiting-hold-target-preflight-all-golden.json` | 1 | 13 | pass (0 errors) | pass (1/1 inferred rows) | unavailable | pass (0) | pass (0 rows, 0 claims) | pass (13/13) | 3.863 |
| 2026-06-18T19:57:03Z | `2026-06-18-openrouter-deepseek-v4-post-waiting-hold-target-preflight-all-golden.json` | 2 | 13 | fail (1 error) | pass (1/1 inferred rows) | unavailable | fail (1) | pass (0 rows, 0 claims) | fail (25/26) | 7.924 |
| 2026-06-18T20:10:49Z | `2026-06-18-openrouter-latest-contenders-all-golden.json` | 10 | 13 | fail (54 errors) | fail (0/1 inferred rows) | unavailable | fail (37) | pass (0 rows, 0 claims) | fail (72/130) | 6.749 |
| 2026-06-18T20:27:21Z | `2026-06-18-openrouter-latest-contenders-compat-all-golden.json` | 8 | 13 | fail (53 errors) | unavailable | unavailable | fail (34) | pass (0 rows, 0 claims) | fail (51/104) | 10.282 |
| 2026-06-18T21:12:58Z | `2026-06-18-openrouter-repeat-stage-a-current-contenders.json` | 20 | 3 | pass (0 errors) | fail (58/60) | fail (3) | pass (0) | pass (0 rows, 0 claims) | fail (56/60) | 2.737 |
| 2026-06-18T21:24:08Z | `2026-06-18-openrouter-repeat-all-golden-shortlist.json` | 9 | 13 | pass (0 errors) | pass (117/117) | pass (0) | pass (0) | pass (0 rows, 0 claims) | pass (117/117) | 4.501 |
| 2026-06-18T21:29:37Z | `2026-06-18-openrouter-latest-contenders-compat-repeat-stage-a.json` | 16 | 3 | fail (26 errors) | pass (22/22) | pass (0, 39 shadowed) | pass (0) | pass (0 rows, 0 claims) | fail (9/48) | 5.677 |
| 2026-06-18T22:44:43Z | `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn.json` | 9 | 26 | fail (3 errors) | fail (225/231) | fail (4, 2 shadowed) | fail (8) | pass (0 rows, 0 claims) | fail (225/234) | 2.904 |
| 2026-06-18T23:09:02Z | `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn-post-guard.json` | 9 | 26 | fail (2 errors) | fail (231/232) | pass (0, 1 shadowed) | fail (3) | pass (0 rows, 0 claims) | fail (231/234) | 2.685 |
| 2026-06-19T08:31:35Z | `2026-06-19-openrouter-repeat-all-golden-shortlist-36turn.json` | 9 | 36 | fail (2 errors) | fail (274/322) | fail (39, 13 shadowed) | fail (38) | pass (0 rows, 0 claims) | fail (236/324) | 5.16 |
| 2026-06-19T09:09:28Z | `2026-06-19-openrouter-repeat-all-golden-shortlist-37turn.json` | 9 | 37 | fail (1 error) | fail (276/332) | fail (44, 4 shadowed) | fail (35) | pass (0 rows, 0 claims) | fail (234/333) | 3.995 |
| 2026-06-19T09:47:03Z | `2026-06-19-openrouter-repeat-all-golden-shortlist-39turn.json` | 9 | 39 | fail (2 errors) | fail (279/349) | fail (57, 16 shadowed) | fail (43) | pass (0 rows, 0 claims) | fail (228/351) | 4.734 |

## Held-Out Trend

| Artifact | Rows with data | Held-out semantic | Held-out pass rate | Held-out final-state failures |
| --- | ---: | ---: | ---: | ---: |
| `2026-06-18-openrouter-expanded-all-golden-matrix.json` | 0 | - | - | - |
| `2026-06-18-openrouter-coding-candidate-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-deepseek-v4-fair-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-gpt55-oracle-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-gpt55-post-policy-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-deepseek-v4-post-policy-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-gpt55-post-preflight-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-deepseek-v4-post-preflight-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-gpt55-post-completion-preflight-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-deepseek-v4-post-completion-preflight-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-gpt55-post-waiting-hold-target-preflight-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-deepseek-v4-post-waiting-hold-target-preflight-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-latest-contenders-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-latest-contenders-compat-all-golden.json` | 0 | - | - | - |
| `2026-06-18-openrouter-repeat-stage-a-current-contenders.json` | 0 | - | - | - |
| `2026-06-18-openrouter-repeat-all-golden-shortlist.json` | 0 | - | - | - |
| `2026-06-18-openrouter-latest-contenders-compat-repeat-stage-a.json` | 0 | - | - | - |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn.json` | 0 | - | - | - |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn-post-guard.json` | 0 | - | - | - |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-36turn.json` | 0 | - | - | - |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-37turn.json` | 0 | - | - | - |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-39turn.json` | 0 | - | - | - |

## Deterministic Attribution

| Artifact | Rows with data | Brain ops | Deterministic ops | Deterministic share | Counts |
| --- | ---: | ---: | ---: | ---: | --- |
| `2026-06-18-openrouter-expanded-all-golden-matrix.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-coding-candidate-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-deepseek-v4-fair-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-gpt55-oracle-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-gpt55-post-policy-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-deepseek-v4-post-policy-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-gpt55-post-preflight-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-deepseek-v4-post-preflight-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-gpt55-post-completion-preflight-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-deepseek-v4-post-completion-preflight-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-gpt55-post-waiting-hold-target-preflight-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-deepseek-v4-post-waiting-hold-target-preflight-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-latest-contenders-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-latest-contenders-compat-all-golden.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-repeat-stage-a-current-contenders.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-repeat-all-golden-shortlist.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-latest-contenders-compat-repeat-stage-a.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn.json` | 0 | 0 | 0 | - | - |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn-post-guard.json` | 0 | 0 | 0 | - | - |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-36turn.json` | 0 | 0 | 0 | - | - |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-37turn.json` | 0 | 0 | 0 | - | - |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-39turn.json` | 0 | 0 | 0 | - | - |

## Behavior Coverage

- Manifest: `Fixtures/golden-opsets/corpus-manifest.json`
- Fixtures: 27; held-out fixtures: 7.
- Turns: 42; held-out turns: 16.
- Behavior tags: advance-after-confirmation, clarify-before-routing, complete-and-waiting, complete-task-and-project-done, completion-followup, correction, defer-date-retraction, destructive-confirmation, direct-inbox-someday, due-date, existing-project-routing, inbox-project-first-action, inbox-someday-targeting, low-friction-pushback, multi-action-drop, name-dictionary, new-action-followup, next-action-quality, ongoing-verification, project-shape-disambiguation, project-walk-editing, rename-due, reviewed-advance, routing-retarget, single-action-routing, someday-routing, trailing-speech, waiting-subtype.
- Held-out behavior tags: clarify-before-routing, completion-followup, existing-project-routing, low-friction-pushback, name-dictionary, new-action-followup, next-action-quality, ongoing-verification, project-shape-disambiguation, rename-due, single-action-routing.
- Duplicate utterances: 6.
  - `get rid of the other open actions. delete them all.`: june-12-drop-open-actions#1, june-12-drop-multiple-open-actions-confirmation#1
  - `make this a project called redacted framed-photo plan. the next action is look up the photo size.`: june-12-inbox-project-action#1, june-12-inbox-project-first-action-full-session#1
  - `put this on the someday maybe list.`: june-12-someday-route#1, june-12-direct-inbox-someday-task-target#1
  - `this is a project.`: june-09-single-action-routing#1, june-09-project-shape-before-action#1
  - `we can complete this. we are now waiting on a reply from the accountant.`: june-12-complete-waiting#1, june-12-complete-waiting-subtype#1
  - `yes.`: june-09-drop-confirmation-then-advance#1, june-12-drop-multiple-open-actions-confirmation#2

| Behavior | Status | Reason |
| --- | --- | --- |
| reference-to-obsidian-routing | owned-gap | Needs transcript-backed fixture or generated source with clear expected reference operation. |
| two-minute-momentum-check | schema-gap | Current JSONL can ban unsafe phrases but cannot assert positive suggestion intent cleanly. |
| recurring-action-freshness | fixture-data-gap | Needs recurrence history fields in the session fixture before ground truth is meaningful. |

## Deltas

| Artifact | Corpus turns | Provider errors | Semantic rate | Planner failures | Final-state failures | Median sec/turn |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `2026-06-18-openrouter-expanded-all-golden-matrix.json` | - | - | - | - | - | - |
| `2026-06-18-openrouter-coding-candidate-all-golden.json` | 0 | +18 | -0.052 | - | - | -4.201 |
| `2026-06-18-openrouter-deepseek-v4-fair-all-golden.json` | 0 | -29 | +0.436 | - | - | -4.352 |
| `2026-06-18-openrouter-gpt55-oracle-all-golden.json` | 0 | -1 | +0.154 | - | - | -3.538 |
| `2026-06-18-openrouter-gpt55-post-policy-all-golden.json` | 0 | 0 | +0.154 | - | - | +0.621 |
| `2026-06-18-openrouter-deepseek-v4-post-policy-all-golden.json` | 0 | +4 | -0.308 | - | - | +8.723 |
| `2026-06-18-openrouter-gpt55-post-preflight-all-golden.json` | 0 | -4 | +0.308 | - | - | -12.308 |
| `2026-06-18-openrouter-deepseek-v4-post-preflight-all-golden.json` | 0 | +1 | -0.154 | - | - | +5.323 |
| `2026-06-18-openrouter-gpt55-post-completion-preflight-all-golden.json` | 0 | -1 | +0.154 | - | - | -4.315 |
| `2026-06-18-openrouter-deepseek-v4-post-completion-preflight-all-golden.json` | 0 | +2 | -0.154 | - | - | +5.898 |
| `2026-06-18-openrouter-gpt55-post-waiting-hold-target-preflight-all-golden.json` | 0 | -2 | +0.154 | - | - | -8.522 |
| `2026-06-18-openrouter-deepseek-v4-post-waiting-hold-target-preflight-all-golden.json` | 0 | +1 | -0.038 | - | - | +4.061 |
| `2026-06-18-openrouter-latest-contenders-all-golden.json` | 0 | +53 | -0.408 | - | - | -1.175 |
| `2026-06-18-openrouter-latest-contenders-compat-all-golden.json` | 0 | -1 | -0.064 | - | - | +3.533 |
| `2026-06-18-openrouter-repeat-stage-a-current-contenders.json` | -10 | -53 | +0.443 | - | - | -7.545 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist.json` | +10 | 0 | +0.067 | -2 | -3 | +1.764 |
| `2026-06-18-openrouter-latest-contenders-compat-repeat-stage-a.json` | -10 | +26 | -0.812 | 0 | 0 | +1.176 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn.json` | +23 | -23 | +0.774 | +6 | +4 | -2.773 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn-post-guard.json` | 0 | -1 | +0.025 | -5 | -4 | -0.219 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-36turn.json` | +10 | 0 | -0.259 | +47 | +39 | +2.475 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-37turn.json` | +1 | -1 | -0.025 | +8 | +5 | -1.165 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-39turn.json` | +2 | +1 | -0.053 | +14 | +13 | +0.739 |

## Best Rows Per Artifact

| Artifact | Model | Policy | Trial | Semantic | Provider | Planner | Final-state | Seconds |
| --- | --- | --- | ---: | ---: | ---: | --- | ---: | ---: |
| `2026-06-18-openrouter-expanded-all-golden-matrix.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 6/13 | 0 | inferred fail | - | 167.6 |
| `2026-06-18-openrouter-expanded-all-golden-matrix.json` | `google/gemini-2.5-flash` | `strict-medium-reasoning` | 1 | 6/13 | 0 | inferred fail | - | 294.036 |
| `2026-06-18-openrouter-expanded-all-golden-matrix.json` | `anthropic/claude-sonnet-4.6` | `strict-medium-reasoning` | 1 | 3/13 | 3 | provider-shadowed | - | 239.861 |
| `2026-06-18-openrouter-coding-candidate-all-golden.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 7/13 | 0 | inferred fail | - | 196.93 |
| `2026-06-18-openrouter-coding-candidate-all-golden.json` | `qwen/qwen3-coder` | `strict-medium-reasoning` | 1 | 4/13 | 0 | inferred fail | - | 134.672 |
| `2026-06-18-openrouter-coding-candidate-all-golden.json` | `qwen/qwen3-235b-a22b-2507` | `strict-medium-reasoning` | 1 | 3/13 | 2 | provider-shadowed | - | 128.823 |
| `2026-06-18-openrouter-deepseek-v4-fair-all-golden.json` | `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | 10/13 | 0 | inferred fail | - | 184.959 |
| `2026-06-18-openrouter-deepseek-v4-fair-all-golden.json` | `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | 8/13 | 1 | provider-shadowed | - | 126.553 |
| `2026-06-18-openrouter-gpt55-oracle-all-golden.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 11/13 | 0 | inferred fail | - | 109.754 |
| `2026-06-18-openrouter-gpt55-post-policy-all-golden.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 13/13 | 0 | inferred pass | - | 117.838 |
| `2026-06-18-openrouter-deepseek-v4-post-policy-all-golden.json` | `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | 10/13 | 2 | provider-shadowed | - | 325.49 |
| `2026-06-18-openrouter-deepseek-v4-post-policy-all-golden.json` | `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | 8/13 | 2 | provider-shadowed | - | 136.984 |
| `2026-06-18-openrouter-gpt55-post-preflight-all-golden.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 13/13 | 0 | inferred pass | - | 71.232 |
| `2026-06-18-openrouter-deepseek-v4-post-preflight-all-golden.json` | `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | 11/13 | 0 | inferred fail | - | 90.447 |
| `2026-06-18-openrouter-deepseek-v4-post-preflight-all-golden.json` | `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | 11/13 | 1 | provider-shadowed | - | 190.408 |
| `2026-06-18-openrouter-gpt55-post-completion-preflight-all-golden.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 13/13 | 0 | inferred pass | - | 84.326 |
| `2026-06-18-openrouter-deepseek-v4-post-completion-preflight-all-golden.json` | `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | 12/13 | 0 | inferred fail | - | 66.979 |
| `2026-06-18-openrouter-deepseek-v4-post-completion-preflight-all-golden.json` | `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | 10/13 | 2 | provider-shadowed | - | 255.021 |
| `2026-06-18-openrouter-gpt55-post-waiting-hold-target-preflight-all-golden.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 13/13 | 0 | inferred pass | - | 50.225 |
| `2026-06-18-openrouter-deepseek-v4-post-waiting-hold-target-preflight-all-golden.json` | `deepseek/deepseek-v4-flash` | `strict-exclude-reasoning` | 1 | 13/13 | 0 | inferred pass | - | 48.555 |
| `2026-06-18-openrouter-deepseek-v4-post-waiting-hold-target-preflight-all-golden.json` | `deepseek/deepseek-v4-pro` | `strict-exclude-reasoning` | 1 | 12/13 | 1 | provider-shadowed | - | 157.471 |
| `2026-06-18-openrouter-latest-contenders-all-golden.json` | `minimax/minimax-m3` | `strict-exclude-reasoning` | 1 | 12/13 | 0 | inferred fail | - | 44 |
| `2026-06-18-openrouter-latest-contenders-all-golden.json` | `z-ai/glm-5.2` | `strict-exclude-reasoning` | 1 | 11/13 | 2 | provider-shadowed | - | 40.667 |
| `2026-06-18-openrouter-latest-contenders-all-golden.json` | `moonshotai/kimi-k2.7-code` | `strict-exclude-reasoning` | 1 | 10/13 | 3 | provider-shadowed | - | 111.273 |
| `2026-06-18-openrouter-latest-contenders-compat-all-golden.json` | `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | 11/13 | 2 | provider-shadowed | - | 52.415 |
| `2026-06-18-openrouter-latest-contenders-compat-all-golden.json` | `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | 10/13 | 3 | provider-shadowed | - | 129.031 |
| `2026-06-18-openrouter-latest-contenders-compat-all-golden.json` | `moonshotai/kimi-k2.7-code` | `json-mode-fallback` | 1 | 5/13 | 8 | provider-shadowed | - | 74.481 |
| `2026-06-18-openrouter-repeat-stage-a-current-contenders.json` | `qwen/qwen3-coder` | `strict-medium-reasoning` | 5 | 3/3 | 0 | 3/3 | 0 | 3.135 |
| `2026-06-18-openrouter-repeat-stage-a-current-contenders.json` | `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | 3/3 | 0 | 3/3 | 0 | 3.367 |
| `2026-06-18-openrouter-repeat-stage-a-current-contenders.json` | `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 4 | 3/3 | 0 | 3/3 | 0 | 3.557 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist.json` | `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | 13/13 | 0 | 13/13 | 0 | 37.718 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 13/13 | 0 | 13/13 | 0 | 46.875 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist.json` | `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | 13/13 | 0 | 13/13 | 0 | 48.738 |
| `2026-06-18-openrouter-latest-contenders-compat-repeat-stage-a.json` | `minimax/minimax-m3` | `schema-no-reasoning-param` | 1 | 3/3 | 0 | 3/3 | 0 | 4.594 |
| `2026-06-18-openrouter-latest-contenders-compat-repeat-stage-a.json` | `z-ai/glm-5.2` | `schema-no-reasoning-param` | 1 | 3/3 | 0 | 3/3 | 0 | 16.072 |
| `2026-06-18-openrouter-latest-contenders-compat-repeat-stage-a.json` | `moonshotai/kimi-k2.7-code` | `schema-no-reasoning-param` | 1 | 3/3 | 0 | 3/3 | 0 | 22.029 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 26/26 | 0 | 26/26 | 0 | 70.229 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | 26/26 | 0 | 26/26 | 0 | 75.507 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 2 | 26/26 | 0 | 26/26 | 0 | 78.367 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn-post-guard.json` | `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 2 | 26/26 | 0 | 26/26 | 0 | 51.17 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn-post-guard.json` | `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | 26/26 | 0 | 26/26 | 0 | 51.873 |
| `2026-06-18-openrouter-repeat-all-golden-shortlist-26turn-post-guard.json` | `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | 26/26 | 0 | 26/26 | 0 | 59.814 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-36turn.json` | `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | 28/36 | 0 | 33/36 | 4 | 338.123 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-36turn.json` | `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | 26/36 | 0 | 31/36 | 6 | 126.121 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-36turn.json` | `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | 26/36 | 0 | 31/36 | 6 | 131.042 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-37turn.json` | `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 1 | 27/37 | 0 | 32/37 | 3 | 141.053 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-37turn.json` | `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 1 | 27/37 | 0 | 32/37 | 5 | 300.333 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-37turn.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 3 | 27/37 | 0 | 31/37 | 4 | 173.967 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-39turn.json` | `openai/gpt-5.5` | `strict-medium-reasoning` | 1 | 26/39 | 0 | 32/39 | 6 | 179.807 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-39turn.json` | `deepseek/deepseek-v3.2` | `strict-medium-reasoning` | 3 | 26/39 | 0 | 32/39 | 7 | 125.331 |
| `2026-06-19-openrouter-repeat-all-golden-shortlist-39turn.json` | `deepseek/deepseek-v4-pro` | `strict-medium-reasoning` | 3 | 27/39 | 0 | 32/39 | 8 | 247.643 |

## Gate Rules

- Provider passes when a row has zero provider errors.
- Planner uses explicit planner pass counts when present. Older provider-clean rows use target, argument, precision, and recall averages.
- Final-state uses `finalStateFailures` when present and excludes provider-shadowed failures from pass/fail status.
- Flow counts failed turns whose actual flow differs from the expected flow.
- Voice counts voice-budget row failures and unsafe write claims.
- Semantic passes when `semanticPassed` equals `totalTurns`.
- Latency reports median seconds per turn and does not set a pass/fail gate.
