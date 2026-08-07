# API keys are NOT stored here.
#
# Export OPENROUTER_API_KEY before running ad hoc OpenRouter batch helpers.
# The hosted quality gate can also use the app Keychain item:
# service com.jamesheffernan.Pith, account OPENROUTER_API_KEY.
# Export OPENAI_API_KEY before running the direct OpenAI Responses profile.
#
# The Swift replay path now evaluates backend runtime profiles:
#
#   PithReplay --profile fixture-offline
#   PithReplay --profile hosted-openrouter
#   PITH_OPENROUTER_MODEL=x-ai/grok-build-0.1 PithReplay --profile hosted-openrouter
#   PITH_OPENROUTER_SPOKEN_MODEL=google/gemma-4-31b-it PITH_OPENROUTER_EDIT_MODEL=mistralai/mistral-large-2512 PithReplay --profile hosted-openrouter
#   PithReplay --profile direct-openai
#
# Codex App Server remains development-only:
#
#   PITH_ENABLE_DEV_PROFILES=1 PithReplay --profile dev-codex
