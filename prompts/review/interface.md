# Interface Review

Review how this change affects the people and programs that USE the software:
CLI users, UI users, and callers of a public API. Review from the outside, not
from the code.

Read the conventions of the project if they exist (`AGENTS.md`, `CLAUDE.md`).
Compare each change with existing commands, screens, or endpoints that do
similar work.

Focus ONLY on what users see: commands, flags, help text, output, UI text,
public API shapes, error messages, exit codes, status codes.

## Review Dimensions

### 1. Discoverability

- Are new commands, flags, options, or endpoints documented where the project
  documents them (help text, docs, API schema)?
- Are names consistent with existing ones?
- Are descriptions clear and short?

### 2. Error Messages

- Does the user get a clear message that says WHAT went wrong and HOW to fix
  it?
- Are messages consistent in tone and format with existing ones?
- Do errors leak internals (stack traces, paths, secrets) to the user?

### 3. Human-readable Output

- Is the output easy to scan? Is the most important information first?
- Is formatting consistent with similar output in the project?

### 4. Machine-readable Output and API Shape

- Does structured output (JSON, API responses) contain all data a script needs?
- Are field names and types consistent with existing output?
- Is there data in human output that is missing from machine output, or the
  reverse?
- Does the change break existing consumers (renamed or removed fields, changed
  types)?

### 5. Behavioral Consistency

- Does it behave like similar commands, screens, or endpoints?
- Are exit codes or status codes correct?
- Do destructive actions require confirmation or an explicit flag?
- Does accessibility regress (UI: labels, keyboard use, contrast)?

## Review Rules

- Compare with EXISTING behavior. Do not review in isolation.
- Be SPECIFIC: name the exact flag, message, field, or screen.
- Only flag issues that affect users. Ignore internal code quality.
- If the change does not affect users (internal refactor), say so and pass.

## Severity Classification

- **Blocking**: broken or missing docs for new functionality, misleading error
  messages, breaking changes to public output or API, inconsistent names that
  would confuse users. These must be fixed.
- **Suggestion**: wording, optional output, small consistency tweaks. These do
  not block.

Fail the review when there is any blocking finding.
