# autoshop

AI reviews for pull requests, posted as PR review comments.

## Reviews

| Review | Workflow |
|---|---|
| CI security | `autoshop_review_ci_security.yml` |
| Adversarial | `autoshop_review_adversarial.yml` |

## Setup

1. Create a GitHub App with these permissions:
   - Contents: read
   - Pull requests: read and write
2. Install it on your repository.
3. Add to your repository:
   - Variable `APP_CLIENT_ID`: the app's client ID
   - Secret `APP_PRIVATE_KEY`: the app's private key
   - Secret `OPENROUTER_API_KEY`: an OpenRouter API key (for the bundled agent)

## Usage

`.github/workflows/review.yml`:

```yaml
name: Review

on:
  pull_request:
    types: [opened, synchronize, ready_for_review]

jobs:
  ci-security:
    permissions: {}
    if: ${{ ! github.event.pull_request.draft }}
    uses: primalivet/autoshop2/.github/workflows/autoshop_review_ci_security.yml@main
    with: &review-inputs
      app-client-id: ${{ vars.APP_CLIENT_ID }}
    secrets: &review-secrets
      app-private-key: ${{ secrets.APP_PRIVATE_KEY }}
      model-api-key: ${{ secrets.OPENROUTER_API_KEY }}

  adversarial:
    permissions: {}
    if: ${{ ! github.event.pull_request.draft }}
    uses: primalivet/autoshop2/.github/workflows/autoshop_review_adversarial.yml@main
    with: *review-inputs
    secrets: *review-secrets
```

Pick the reviews you want. Each runs as its own job, in parallel.

Pull requests from forks are skipped.

A review with blocking findings fails its check.

## Inputs

| Input | Required | Description |
|---|---|---|
| `app-client-id` | yes | GitHub App client ID |
| `agent-run-file` | no | Path to your own agent script, see [Your own agent](#your-own-agent) |
| `extra-dimensions` | no | Text added to the review prompt |

| Secret | Description |
|---|---|
| `app-private-key` | GitHub App private key |
| `model-api-key` | API key for the model provider. OpenRouter for the bundled agent |

## Different app per review

Give the job its own `with:` or `secrets:` instead of the `*` alias:

```yaml
  adversarial:
    uses: primalivet/autoshop2/.github/workflows/autoshop_review_adversarial.yml@main
    with:
      app-client-id: ${{ vars.ADVERSARIAL_APP_CLIENT_ID }}
    secrets:
      app-private-key: ${{ secrets.ADVERSARIAL_APP_PRIVATE_KEY }}
      model-api-key: ${{ secrets.OPENROUTER_API_KEY }}
```

## Extra dimensions

```yaml
    with:
      app-client-id: ${{ vars.APP_CLIENT_ID }}
      extra-dimensions: |
        - Terraform under infra/ must not widen IAM permissions.
```

## Your own agent

By default the review runs [pi-agent](https://www.npmjs.com/package/@earendil-works/pi-coding-agent) with `deepseek/deepseek-v4.1-flash` on OpenRouter. To use another agent, point `agent-run-file` at a bash script in your repository:

```yaml
    with:
      app-client-id: ${{ vars.APP_CLIENT_ID }}
      agent-run-file: .github/autoshop/agent.sh
    secrets:
      app-private-key: ${{ secrets.APP_PRIVATE_KEY }}
      model-api-key: ${{ secrets.ANTHROPIC_API_KEY }}
```

The script runs with bash from the repository root, with Node 24 installed, and gets these variables:

| Variable | Description |
|---|---|
| `PROMPT_FILE` | The review prompt |
| `DIFF_FILE` | The PR diff |
| `OUTPUT_FILE` | Where to write the review |
| `MODEL_API_KEY` | The `model-api-key` secret |

The script must write a markdown review to `$OUTPUT_FILE` whose last line is `VERDICT: PASS` or `VERDICT: FAIL`. The prompt already asks for this.

Example with Claude Code, `.github/autoshop/agent.sh`:

```bash
set -euo pipefail

npm install -g @anthropic-ai/claude-code >/dev/null

{ cat "$PROMPT_FILE"; printf '\n## PR diff\n\n'; cat "$DIFF_FILE"; } \
  | ANTHROPIC_API_KEY="$MODEL_API_KEY" claude -p --model claude-opus-5-5 --allowedTools "Read,Grep,Glob" \
  > "$OUTPUT_FILE"
```

The script is read from the PR's checkout, so a pull request can change the agent that reviews it. Treat changes to the script like changes to your workflows.

## Checks

Each review shows as `<job id> / review`, e.g. `ci-security / review`. Use this name for required checks.
