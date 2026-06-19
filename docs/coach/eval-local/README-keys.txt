# API keys are NOT stored here.
#
# Export OPENROUTER_API_KEY before running ad hoc OpenRouter batch helpers.
# The hosted quality gate can also use the app Keychain item:
# service com.jamesheffernan.VocalReview, account OPENROUTER_API_KEY.
# Export OPENAI_API_KEY before running the direct OpenAI Responses profile.
#
# The Swift replay path now evaluates backend runtime profiles:
#
#   VocalReviewReplay --profile fixture-offline
#   VocalReviewReplay --profile hosted-openrouter
#   VOCAL_REVIEW_OPENROUTER_MODEL=x-ai/grok-build-0.1 VocalReviewReplay --profile hosted-openrouter
#   VOCAL_REVIEW_OPENROUTER_SPOKEN_MODEL=google/gemma-4-31b-it VOCAL_REVIEW_OPENROUTER_EDIT_MODEL=mistralai/mistral-large-2512 VocalReviewReplay --profile hosted-openrouter
#   VocalReviewReplay --profile direct-openai
#
# Codex App Server remains development-only:
#
#   VOCAL_REVIEW_ENABLE_DEV_PROFILES=1 VocalReviewReplay --profile dev-codex
