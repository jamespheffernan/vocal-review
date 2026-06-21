# Last30Days Harness Research Summary - 2026-06-18

## Source Runs

- `/Users/jamesheffernan/Documents/Last30Days/stateful-ai-agent-evaluation-tool-calls-golden-trace-replay-raw-vocal-review-harness-01.md`
- `/Users/jamesheffernan/Documents/Last30Days/function-calling-evals-tool-use-evaluation-argument-accuracy-target-accuracy-raw-vocal-review-harness-02.md`
- `/Users/jamesheffernan/Documents/Last30Days/ai-agent-evals-final-state-assertions-postconditions-trajectory-evaluation-raw-vocal-review-harness-03.md`
- `/Users/jamesheffernan/Documents/Last30Days/llm-structured-output-reliability-json-schema-invalid-json-provider-compatibility-openrouter-raw-vocal-review-harness-04.md`
- `/Users/jamesheffernan/Documents/Last30Days/natural-language-command-assistant-deterministic-policy-layer-llm-planner-executor-validator-raw-vocal-review-harness-05.md`

## Vocabulary That Fits Vocal Review

- Trace replay
- Trajectory evaluation
- Behavioral evals
- Tool-use evals
- Golden dataset or golden trace replay
- Step-level traces
- Provider compatibility
- Structured output conformance
- Artifact-backed postconditions
- Policy layer
- Trace boundary validator
- Plan-then-apply
- Deterministic preflight
- Final-state assertions

## Main Read

The search results support the direction already emerging in the harness work. The right target is not a better final-answer judge. It is a trace-level harness that proves the model called the right tools, with the right arguments, against the right targets, and left the system in the right state.

The strongest repeated warning is that output-only evals stay green while behavior regresses. The most relevant examples were agents that stopped calling required tools, agents that changed extra state outside the task, and runs that passed binary metrics while hiding duplicate tool/API calls.

## Harness Lanes To Build

1. Provider gate

   Measure timeout, missing content, invalid JSON, schema rejection, and provider-specific request compatibility before scoring model intelligence.

2. Intent and slot gate

   Score operation recall, operation precision, argument accuracy, and exact text capture. Keep this as the model-owned lane.

3. Target-resolution gate

   Score task, project, staged ref, destination, and destructive-operation targets. Destructive operations should require explicit targets in fixtures.

4. Policy gate

   Move product rules into deterministic code: `move on` means reviewed, `due today` resolves to the fixed review date, `complete and waiting` creates both operations, and multi-drop expands over known open actions.

5. Final-state gate

   Add post-turn snapshot assertions: active staged refs, absent refs, focus index, stage/substep, staged-operation count, confirmation states, and target bindings.

6. Voice gate

   Score spoken output separately from edit planning: word budget, unsafe write claims, required phrases, banned phrases, and number of questions.

7. Runtime parity gate

   Every hosted matrix row should capture effective request policy, provider model, schema mode, supported parameters, credential source, timeout, and spoken/edit model split.

## Design Implications

Vocal Review should keep the front door conversational. The narrowing should happen after the utterance enters the system.

The model should infer fuzzy intent and slots. Deterministic code should validate, normalize, route, target, apply policy, and prove final state. The phrase from the research that best matches this is: LLM decides what, harness decides if.

## Immediate Priorities

1. Split the current semantic score into provider, intent/slot, target, policy, final-state, flow, and voice gates.
2. Add final-state assertions to `GoldenReplay`, starting with active/absent staged refs and focus index.
3. Add fixture schema validation that rejects destructive expected operations without targets.
4. Add provider-call attribution so `invalidJSON`, `missingContent`, and timeouts name the spoken call or edit call.
5. Add a strict structured-output compatibility lane for OpenRouter models before judging Qwen, Kimi, MiniMax, GLM, or Step on task competence.
6. Keep broadening the corpus from June 9 and June 12, but gate each new fixture by source confidence and expected post-state.
