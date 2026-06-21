# Post-Deterministic All-Golden Replay Summary

Generated: 2026-06-18

## Correction

The first post-refactor closeout only tested the new deterministic repair against the Stage A replay slice. That slice was the main regression case, but it was not the full committed ground-truth corpus.

The committed golden-opset corpus has five turns:

| Fixture | Turns | Session fixture | Purpose |
| --- | ---: | --- | --- |
| `Fixtures/golden-opsets/stage-a-project-walk.jsonl` | 3 | `stage-a` | Stage A compound edit, retract, and hold/defer regression |
| `Fixtures/golden-opsets/transcript-ground-truth-regressions.jsonl` | 1 | `inbox-project` | Transcript-derived inbox project plus first action |
| `Fixtures/golden-opsets/gtd-next-action-quality.jsonl` | 1 | `stage-a` | Next-action quality guardrail for vague "looking into" phrasing |

## Hosted Focused Matrix

Same focused model set, one trial per fixture:

| Edit model | Exact | Semantic | Provider errors | Readout |
| --- | ---: | ---: | ---: | --- |
| `openai/gpt-5.5` | 5/5 | 5/5 | 0 | Clean across all committed golden turns |
| `google/gemini-2.5-flash` | 4/5 | 4/5 | 0 | Passes Stage A and transcript fixture; fails the GTD quality guardrail by creating a next action for vague phrasing |
| `google/gemma-4-31b-it` | 1/5 | 1/5 | 4 | Not viable in this role; invalid JSON, missing content, and timeout behavior |
| `anthropic/claude-sonnet-4.6` | 1/5 | 1/5 | 3 | Not interpretable from this run because provider timeouts dominate |

## Fixture-Level Results

| Fixture | Gemini 2.5 Flash | GPT-5.5 | Gemma 4 31B | Claude Sonnet 4.6 |
| --- | ---: | ---: | ---: | ---: |
| Stage A | 3/3 | 3/3 | 1/3 | 1/3 |
| Transcript inbox | 1/1 | 1/1 | 0/1 | 0/1 |
| GTD quality | 0/1 | 1/1 | 0/1 | 0/1 |

## Offline Fixture Run

Offline replay passes the Stage A and transcript-derived fixtures. It fails `gtd-next-action-quality.jsonl` because the `fixture-offline` backend is a canned response path and currently emits Stage A edits for the unrelated "Looking into..." utterance.

That is a harness gap, not proof that the engine must create the wrong action. Hosted replay shows the live model behavior: GPT-5.5 handles the guardrail, while Gemini creates an extra `createNextAction`.

## Report Artifacts

- `docs/review-artifacts/2026-06-18-openrouter-post-deterministic-stage-a-focused.md`
- `docs/review-artifacts/2026-06-18-openrouter-post-deterministic-transcript-focused.md`
- `docs/review-artifacts/2026-06-18-openrouter-post-deterministic-gtd-quality-focused.md`

## Interpretation

The deterministic repair fixed the Stage A failure class for Gemini and GPT-5.5. It did not make Gemini safe across all committed ground truth. The remaining Gemini failure is a next-action quality problem: it treats vague investigation wording as an actionable next action.

The next refactor slice should add a deterministic next-action quality gate before staging model-created actions. That gate should block or clarify titles that start with weak gerunds such as "looking into" unless the utterance contains a concrete command, object, and done condition.
