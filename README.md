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
   - Secret `OPENROUTER_API_KEY`: an OpenRouter API key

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
      model: z-ai/glm-5.3
      app-client-id: ${{ vars.APP_CLIENT_ID }}
    secrets: &review-secrets
      app-private-key: ${{ secrets.APP_PRIVATE_KEY }}
      openrouter-api-key: ${{ secrets.OPENROUTER_API_KEY }}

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
| `model` | yes | OpenRouter model ID |
| `app-client-id` | yes | GitHub App client ID |
| `extra-dimensions` | no | Text added to the review prompt |

| Secret | Description |
|---|---|
| `app-private-key` | GitHub App private key |
| `openrouter-api-key` | OpenRouter API key |

## Different model or app per review

Give the job its own `with:` or `secrets:` instead of the `*` alias:

```yaml
  adversarial:
    uses: primalivet/autoshop2/.github/workflows/autoshop_review_adversarial.yml@main
    with:
      model: anthropic/claude-opus-5.5
      app-client-id: ${{ vars.ADVERSARIAL_APP_CLIENT_ID }}
    secrets:
      app-private-key: ${{ secrets.ADVERSARIAL_APP_PRIVATE_KEY }}
      openrouter-api-key: ${{ secrets.OPENROUTER_API_KEY }}
```

## Extra dimensions

```yaml
    with:
      model: z-ai/glm-5.3
      app-client-id: ${{ vars.APP_CLIENT_ID }}
      extra-dimensions: |
        - Terraform under infra/ must not widen IAM permissions.
```

## Checks

Each review shows as `<job id> / review`, e.g. `ci-security / review`. Use this name for required checks.
