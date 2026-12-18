# autoshop

AI reviews for pull requests, posted as PR review comments.

A review is four actions in a row:

```
setup → pi (or your own agent) → submit → verdict
```

| Action | What it does |
|---|---|
| `setup` | Fetches the PR diff and builds the review prompt |
| `pi` | Runs [pi-agent](https://www.npmjs.com/package/@earendil-works/pi-coding-agent), by default with `deepseek/deepseek-v4.1-flash` on OpenRouter and read-only tools |
| `submit` | Posts the review as a PR review comment |
| `verdict` | Fails the check when the review ends with `VERDICT: FAIL`, or has no verdict |

## Reviews

| Review | `setup` input |
|---|---|
| CI security | `review: ci-security` |
| Adversarial | `review: adversarial` |

## Usage

Add an OpenRouter API key as the repository secret `OPENROUTER_API_KEY`, then add `.github/workflows/review.yml`:

```yaml
name: Review

on:
  pull_request:
    types: [opened, synchronize, ready_for_review]

jobs:
  adversarial:
    if: ${{ ! github.event.pull_request.draft && github.event.pull_request.head.repo.full_name == github.repository }}
    runs-on: ubuntu-latest
    permissions:
      contents: read
      pull-requests: write
    steps:
      - name: Checkout code
        uses: actions/checkout@v6
        with:
          persist-credentials: false
      - name: Setup
        id: setup
        uses: primalivet/autoshop2/actions/setup@main
        with:
          review: adversarial
          repository: ${{ github.repository }}
          pr-number: ${{ github.event.pull_request.number }}
      - name: Agent review
        id: agent-review
        uses: primalivet/autoshop2/actions/pi@main
        env:
          OPENROUTER_API_KEY: ${{ secrets.OPENROUTER_API_KEY }}
        with:
          prompt: ${{ steps.setup.outputs.prompt }}
          pi-args: |
            --provider openrouter
            --model deepseek/deepseek-v4.1-flash
            --tools read,grep,find,ls
            --no-session
      - name: Submit review
        uses: primalivet/autoshop2/actions/submit@main
        with:
          repository: ${{ github.repository }}
          pr-number: ${{ github.event.pull_request.number }}
          review-file: ${{ steps.agent-review.outputs.file }}
      - name: Check verdict
        uses: primalivet/autoshop2/actions/verdict@main
        with:
          review-file: ${{ steps.agent-review.outputs.file }}
```

Pull requests from forks and drafts are skipped. A review with blocking findings fails its check.

## Examples

| Example | |
|---|---|
| [`review_default.yml`](examples/review_default.yml) | The bundled agent, with the built-in `GITHUB_TOKEN` (the one above) |
| [`review_app_token.yml`](examples/review_app_token.yml) | The bundled agent, with a GitHub App token |
| [`review_extra_dimensions.yml`](examples/review_extra_dimensions.yml) | The bundled agent, with extra review dimensions |
| [`review_claude.yml`](examples/review_claude.yml) | Claude Code as the agent |
| [`review_anchors.yml`](examples/review_anchors.yml) | Two reviews in one workflow, sharing steps with YAML anchors |

Copy one to `.github/workflows/` in your repository.

### App token

With the built-in `GITHUB_TOKEN`, reviews are posted by `github-actions`. To post them as your own GitHub App:

1. Create a GitHub App with these permissions:
   - Contents: read
   - Pull requests: read and write
2. Install it on your repository.
3. Add the variable `APP_CLIENT_ID` (the app's client ID) and the secret `APP_PRIVATE_KEY` (the app's private key).

Then use [`review_app_token.yml`](examples/review_app_token.yml).

## Actions

### `setup`

| Input | Required | Description |
|---|---|---|
| `review` | yes | Review to run, see [Reviews](#reviews) |
| `repository` | yes | Repository under review (owner/name) |
| `pr-number` | yes | Number of the pull request under review |
| `extra-dimensions` | no | Text added to the review prompt |
| `token` | no | GitHub token that can read the PR. Defaults to `GITHUB_TOKEN` |

| Output | Description |
|---|---|
| `prompt` | The review prompt. It points the agent at the diff file and asks for the review as its final answer |
| `diff-file` | Path to the PR diff |

### `pi`

| Input | Required | Description |
|---|---|---|
| `prompt` | yes | The prompt |
| `pi-args` | no | Arguments passed to pi. Defaults to `--provider openrouter --model deepseek/deepseek-v4.1-flash --tools read,grep,find,ls --no-session` |

Set the provider's API key in the step's `env:`, e.g. `OPENROUTER_API_KEY` or `ANTHROPIC_API_KEY`. pi reads it from there.

The action always runs pi with `--no-approve`, so project-local code and config from the PR checkout (`.pi/`, `.agents/skills`) never load. Conventions files like `AGENTS.md` do load. Keep `--tools` read-only: the agent reads untrusted PR content.

| Output | Description |
|---|---|
| `file` | Path to pi's output |

### `submit`

| Input | Required | Description |
|---|---|---|
| `repository` | yes | Repository under review (owner/name) |
| `pr-number` | yes | Number of the pull request under review |
| `review` or `review-file` | one of them | The review as a string, or a path to it |
| `token` | no | GitHub token that can write PR reviews. Defaults to `GITHUB_TOKEN` |

### `verdict`

| Input | Required | Description |
|---|---|---|
| `review` or `review-file` | one of them | The review as a string, or a path to it |

## Your own agent

Replace `pi` with any agent that takes the prompt from `setup` and returns a markdown review, as a string or a file, whose last line is `VERDICT: PASS` or `VERDICT: FAIL`. The prompt already asks for this. See [`review_claude.yml`](examples/review_claude.yml).

## Checks

Each review shows as its job id, e.g. `adversarial`. Use that name for required checks.
