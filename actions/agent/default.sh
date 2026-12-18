# Bundled agent: pi-agent against an OpenRouter model.
set -euo pipefail

for var in PROMPT_FILE DIFF_FILE OUTPUT_FILE MODEL_API_KEY; do
  if [[ -z "${!var:-}" ]]; then
    echo "::error::Missing required env variable $var"
    exit 1
  fi
done

MODEL=deepseek/deepseek-v4.1-flash

# Install outside the PR checkout, so a PR-added .npmrc can't redirect the registry.
(cd "$RUNNER_TEMP" && npm install -g "@earendil-works/pi-coding-agent@1.10.0" >/dev/null)

OPENROUTER_API_KEY="$MODEL_API_KEY" pi -p --provider openrouter --model "$MODEL" \
  --tools read,grep,find,ls --no-approve --no-session \
  -- "@$DIFF_FILE" "$(cat "$PROMPT_FILE")" | tee "$OUTPUT_FILE"
