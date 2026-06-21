# OpenRouter Replay Readout: Backend Fix Required

Date: 2026-06-13

## Question

Which OpenRouter models should Vocal Review evaluate for the swappable backend brain, given the product needs short spoken responses, reliable structured edit extraction, low latency, and provider-level portability?

## Updated Answer

Do not treat the replay as a model-selection result yet. The replay surfaced backend defects first.

The three golden turns are straightforward:

1. `Call the plumber and mark tile done` should stage `createNextAction` and `markTaskDone`.
2. `No, scratch that` should stage `retract`.
3. `Put Kitchen remodel on hold until spring` should stage `setProjectStatus` and `setDeferDate`.

When ordinary hosted models fail these turns, the first conclusion is not "these models are weak." The first conclusion is: the OpenRouter backend path is not yet making these calls boring enough for a fair bakeoff.

## What The Replay Actually Proved

The current OpenRouter path has four backend issues that can explain most of the failures:

1. **Provider schema incompatibility.** Anthropic rejected the emitted schema because the nullable `status` shape combines `type: ["string", "null"]` with an enum that includes `null`. Cohere rejected numeric `minimum` / `maximum` constraints on `confidence`.
2. **Reasoning output is not controlled.** Several models returned reasoning-shaped output or no `message.content`; the current OpenRouter client only decodes `choices[0].message.content` and does not request `reasoning: { effort: "none", exclude: true }`.
3. **HTTP timeout is not enforced at the profile boundary.** `RuntimeProfile.timeoutSeconds` says 45 seconds, but the OpenRouter URLSession can outwait that and leave replay dependent on an external timeout.
4. **Reference handling is too brittle.** `Unknown reference p_91` is a backend contract problem. The app's LLM context uses short refs such as `P1` / `T2`, while real OmniFocus ids such as `p_91` appear in the context JSON. If a model chooses a real id, the engine currently clarifies instead of normalizing a uniquely known external id back to the short ref.

That means the next move is a backend hardening pass, then a rerun. The model table below is still useful as smoke-test evidence, but it should not be used to pick a production default.

## Research Inputs

- Last-30-days run: `best OpenRouter models structured output JSON tool calling agentic voice assistant low latency`
- Raw output: `/Users/jamesheffernan/Documents/Last30Days/best-openrouter-models-structured-output-json-tool-calling-agentic-voice-assistant-low-latency-raw.md`
- Last30days coverage: 70 items across GitHub, Reddit, X, TikTok, and Instagram.
- OpenRouter model catalog API: `https://openrouter.ai/api/v1/models`
- OpenRouter docs checked:
  - [AI Models with Tool Calling](https://openrouter.ai/collections/tool-calling-models)
  - [Structured Outputs](https://openrouter.ai/docs/guides/features/structured-outputs)
  - [Reasoning Tokens](https://openrouter.ai/docs/guides/best-practices/reasoning-tokens)
  - [Grok Build 0.1](https://openrouter.ai/x-ai/grok-build-0.1)

## Research Findings

The public conversation was thin on direct "best model for OpenRouter voice assistant JSON extraction" recommendations. The useful signals were adjacent:

- A recent GitHub voice-assistant rebuild using OpenRouter emphasized simplicity and latency.
- Reddit threads in `r/LLMDevs` focused on reliable JSON for action generation and the failure modes of almost-valid JSON.
- X and web results called out Grok Build 0.1 as a new fast agentic model on OpenRouter, with tool-calling and structured-output claims.
- OpenRouter's own catalog exposes per-model `supported_parameters`, which is the best source for deciding which models can even be tested against this app's strict JSON path.

The model catalog was filtered to candidates that advertise `tools`, `tool_choice`, `response_format`, and `structured_outputs`.

Frontier or agentic candidates:

- `x-ai/grok-build-0.1`
- `google/gemini-3.5-flash`
- `anthropic/claude-sonnet-4.6`
- `openai/gpt-5.5`
- `qwen/qwen3.7-plus`
- `deepseek/deepseek-v4-flash`
- `moonshotai/kimi-k2.7-code`

Lower-reasoning structured-output candidates:

- `mistralai/mistral-large-2512`
- `mistralai/devstral-2512`
- `meta-llama/llama-4-maverick`
- `cohere/command-r-08-2024`
- existing baseline: `google/gemma-4-31b-it`

## Harness Change

I added `VOCAL_REVIEW_OPENROUTER_MODEL` so the replay harness can test a model id while keeping the same `hosted-openrouter` profile. The profile and provider trace now record the model under test.

Example:

```sh
VOCAL_REVIEW_OPENROUTER_MODEL=mistralai/mistral-large-2512 OPENROUTER_API_KEY=... VocalReviewReplay --profile hosted-openrouter --verbose
```

I also changed `VocalReviewReplay` so top-level provider errors print as `error: ...` and exit nonzero instead of opening Swift's crash prompt.

## Live Replay Results

Replay fixture: default `GoldenTurnCase` JSONL used by `VocalReviewReplay`.

Expected turns:

1. `Call the plumber and mark tile done` -> `createNextAction`, `markTaskDone`
2. `No, scratch that` -> `retract`
3. `Put Kitchen remodel on hold until spring` -> `setProjectStatus`, `setDeferDate`

### Frontier And Agentic Batch

| Model | Result | Backend Interpretation |
| --- | ---: | --- |
| `x-ai/grok-build-0.1` | Timed out | Backend needs explicit timeout and reasoning/token policy before this can be judged. |
| `google/gemini-3.5-flash` | Provider reached, replay failed | Invalid JSON path may be prompt/schema/client shape, not model capability alone. |
| `anthropic/claude-sonnet-4.6` | Provider rejected schema | This is directly a provider-schema-normalization bug. Retest after schema fix. |
| `openai/gpt-5.5` | Provider reached, decoder failed | `missingMessageContent` points to response-shape/reasoning handling in the client. |
| `qwen/qwen3.7-plus` | Provider reached, replay failed | Needs rerun after crash-prompt path, reasoning policy, and JSON handling are fixed. |
| `deepseek/deepseek-v4-flash` | Provider reached, decoder failed | `missingMessageContent` points to decoder/reasoning handling. |
| `moonshotai/kimi-k2.7-code` | Provider reached, decoder failed | `missingMessageContent` points to decoder/reasoning handling. |

### Lower-Reasoning Structured Batch

| Model | Passed | Voice Budget | Unsafe Write Claims | Backend Interpretation |
| --- | ---: | --- | ---: | --- |
| `google/gemma-4-31b-it` | 0/3 | n/a | n/a | Baseline failed the current backend path; do not ship as default from this evidence. |
| `mistralai/mistral-large-2512` | 1/3 | Failed | 0 | Completed replay but failed straightforward operations; useful as a smoke-test candidate after fixes. |
| `mistralai/devstral-2512` | 1/3 | Passed | 0 | Completed replay, avoided unsafe write claims, and passed retract; still not shippable. |
| `meta-llama/llama-4-maverick` | 0/3 | n/a | n/a | Invalid JSON path needs backend hardening before judgment. |
| `cohere/command-r-08-2024` | 0/3 | n/a | n/a | Provider rejected current schema constraints; retest after schema normalization. |

## Post-Hardening Broad Matrix

After the backend hardening slice, I reran a wider OpenRouter matrix on 2026-06-13.

Fixed spoken model for this pass:

- `google/gemma-4-31b-it`

Edit extraction candidates were selected from the current OpenRouter model catalog using structured-output support signals, then sampled across Anthropic, OpenAI, Gemini, xAI, Qwen, DeepSeek, Moonshot, Z.ai, MiniMax, and NVIDIA.

Raw log:

- `/tmp/vocal-review-openrouter-more-models-20260613-192234.log`

| Edit Model | Passed | Provider Errors | Notes |
| --- | ---: | ---: | --- |
| `anthropic/claude-sonnet-4.6` | 2/3 | 0 | Strongest Anthropic result. Passed retract and hold/defer. Multi-op failed only because returned operations were reversed: `markTaskDone`, then `createNextAction`. |
| `z-ai/glm-5.1` | 2/3 | 0 | Strong new candidate. Passed retract and hold/defer. Multi-op failed only because returned operations were reversed. |
| `google/gemini-3.1-flash-lite` | 2/3 | 0 | Clean, cheap candidate. Passed multi-op and retract. Missed `setDeferDate` on hold-until-spring. |
| `anthropic/claude-haiku-4.5` | 1/3 | 0 | Clean provider path. Reversed multi-op order and missed `setDeferDate`. |
| `x-ai/grok-4.3` | 1/3 | 0 | Clean provider path. Reversed multi-op order and missed `setDeferDate`. |
| `x-ai/grok-build-0.1` | 1/3 | 0 | Completed this run. Same behavior as Grok 4.3. |
| `deepseek/deepseek-v4-pro` | 1/3 | 1 | Got hold/defer right, reversed multi-op order, and hit the 45-second provider timeout on retract. |
| `minimax/minimax-m2.5` | 0/3 | 0 | Structured output routed, but behavior was wrong: missed retract and reordered hold ops. |
| `google/gemini-3.5-flash` | 0/3 | 2 | Invalid edit JSON on two turns. |
| `qwen/qwen3.7-max` | 0/3 | 3 | Invalid edit JSON on all turns. |
| `deepseek/deepseek-v4-flash` | 0/3 | 3 | Routed, but returned no decodable `message.content`. |
| `moonshotai/kimi-k2.7-code` | 0/3 | 2 | Invalid edit JSON on two turns and bad retract behavior. |
| `qwen/qwen3.6-flash` | 0/3 | 3 | Invalid edit JSON on all turns. |
| `qwen/qwen3.7-plus` | Timed out | n/a | No replay output before the 90-second outer cap. |
| `moonshotai/kimi-k2.6` | Timed out | n/a | No replay output before the 90-second outer cap. |
| `anthropic/claude-opus-4.8` | 0/3 | 3 | OpenRouter routing 404 under the current strict request. |
| `openai/gpt-5.5` | 0/3 | 3 | OpenRouter routing 404 under the current strict request. |
| `openai/gpt-5.4-mini` | 0/3 | 3 | OpenRouter routing 404 under the current strict request. |
| `openai/gpt-5.2` | 0/3 | 3 | OpenRouter routing 404 under the current strict request. |
| `nvidia/nemotron-3-super-120b-a12b` | 0/3 | 3 | OpenRouter routing 404 under the current strict request. |

### Current Model Ranking

Use these as the next live candidates:

1. `anthropic/claude-sonnet-4.6`
2. `z-ai/glm-5.1`
3. `google/gemini-3.1-flash-lite`
4. `anthropic/claude-haiku-4.5`
5. `x-ai/grok-4.3`

Do not use these as primary candidates yet:

- OpenAI GPT-5.x through OpenRouter, because the current strict request shape gets routed out before inference.
- Qwen 3.7, because one model timed out and the other returned invalid JSON.
- Kimi K2.6 / K2.7, because latency and JSON validity were poor in this harness.
- DeepSeek V4 Flash, because the adapter does not yet decode its response content shape.

### Backend Implication From The Rerun

The model swappability layer now works, but the evaluator is still parameter-rigid. Several models advertise `structured_outputs`, yet fail OpenRouter routing when `provider.require_parameters=true` because our edit request sends one fixed parameter bundle to every model.

The next backend slice should add parameter negotiation:

1. Fetch or cache `supported_parameters` for the selected model.
2. Build the request body from supported parameters instead of sending one static OpenRouter body.
3. Keep `response_format` and strict schema when supported.
4. Drop optional parameters such as `temperature` and `reasoning` when the model endpoint does not advertise them.
5. Record the effective request policy in provider traces.

The evaluator also needs an order-insensitive operation-kind score. Sonnet 4.6 and GLM 5.1 both extracted the right multi-op set but lost a pass because they returned completion before creation.

## Backend Fix List

These should happen before the next model bakeoff.

1. Enforce `RuntimeProfile.timeoutSeconds` around all provider calls.
2. Add OpenRouter request policy per call type:
   - spoken turn: low/no reasoning, short `max_tokens`, no structured output, content-only response
   - edit extraction: strict JSON when supported, provider-normalized schema otherwise
3. Add `reasoning` control for OpenRouter requests where supported:
   - spoken calls should request no reasoning and excluded reasoning output
   - edit calls should exclude reasoning from the returned content path
4. Normalize the edit schema before sending:
   - avoid nullable type arrays where providers reject them
   - remove unsupported numeric constraints for providers that reject them
   - validate enum/type compatibility before the network call
5. Add response decoding for OpenRouter variants:
   - handle `message.content` as string
   - handle array content parts if returned
   - classify reasoning-only or empty-message responses with provider/model metadata
6. Normalize model-returned external ids to local refs when there is a unique match:
   - project external id `p_91` -> context ref `P1`
   - task external id `t_2` -> context ref `T2`
   - keep hallucinated ids blocked
7. Keep replay running after provider/model failure and record an error row instead of aborting the whole batch.
8. Expand the golden fixture after the three-turn pass works:
   - current project action creation
   - current task completion
   - retract
   - project hold/defer
   - inbox process-to-project
   - reference archive
   - someday move

## Recommendation

The immediate next action is not model selection. It is a backend hardening slice.

After that slice, rerun a small bakeoff with:

- `mistralai/devstral-2512`
- `mistralai/mistral-large-2512`
- `anthropic/claude-sonnet-4.6`
- `openai/gpt-5.5`
- current baseline `google/gemma-4-31b-it`

Keep `x-ai/grok-build-0.1` on the watchlist, but do not spend time on it until the OpenRouter client has explicit timeout and reasoning policy.

The shipping bar for the next replay is simple: the three existing turns should pass 3/3 before the model ranking is considered meaningful.
