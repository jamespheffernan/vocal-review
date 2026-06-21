# OpenRouter Model Comparison Dashboard

HTML artifact:

- `docs/review-artifacts/2026-06-13-openrouter-model-comparison.html`

Local browser URL while the static server is running:

- `http://127.0.0.1:8788/2026-06-13-openrouter-model-comparison.html`

Summary:

- Lead edit-brain candidate: `google/gemini-2.5-flash` with `schema-no-reasoning-param`.
- Stability evidence: 15/15 semantic turns across five post-prompt Gemini trials, with perfect operation recall and precision.
- Premium fallback: `openai/gpt-5.5`.
- Fast fallback: `openai/gpt-5.4-mini` with `strict-exclude-reasoning`.
- Backup: `mistralai/mistral-large-2512`.
- Slow backup: `x-ai/grok-4.3`.

The HTML page compares current post-prompt rows against legacy pre-prompt rows and keeps the stale rows visually separated.
