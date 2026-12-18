# Code Review

Review this change for correctness, conventions and quality.

Read the conventions of the project first, if they exist: `AGENTS.md`,
`CLAUDE.md`, `CONTRIBUTING.md`, and linter or formatter config. Compare the
change with existing code that does similar work.

## Review Dimensions

1. **Convention adherence**: does the change follow the documented conventions
   of the project and the patterns of nearby code?
2. **Bugs and edge cases**: logic errors, off-by-one mistakes, unhandled
   inputs, wrong error handling.
3. **Test coverage**: does new or changed behavior have tests? Do the tests
   live where the project puts tests? Do they test the behavior, not the
   implementation?
4. **Security**: injection, unsafe input handling, secrets in code or logs.
5. **Design**: does the change reuse existing abstractions? Is it the smallest
   change that solves the problem? Does it add dependencies?

## Review Rules

- Every finding must be about a change in the diff. Do not review unchanged
  code.
- Be specific: name the file, line and the input or case that breaks.

## Severity Classification

- **Blocking**: bugs, security issues, type errors, missing tests for new
  behavior, violations of documented project rules. These must be fixed.
- **Suggestion**: style preferences, optional refactoring, documentation
  improvements. These do not block.

Fail the review when there is any blocking finding.
