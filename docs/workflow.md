# Development Workflow

## 1. Start of task

1. Read `AGENT.md`.
2. Read the active section in `TASK.md`.
3. Read relevant architecture, design, research, bug, and decision documents.
4. Inspect repository status and preserve existing user changes.
5. Confirm branch, commit, build tools, dependency versions, and available platform targets.
6. Write acceptance criteria and a short plan for non-trivial work.

## 2. During implementation

- Keep changes focused and modular.
- Avoid mixing UI, project semantics, GPU backend, and platform adapters.
- Add tests alongside behavior.
- Use feature flags only when they have a defined removal/rollout plan.
- Keep diagnostics actionable and avoid sensitive media content in logs.
- Update task status as work progresses.
- Record design or architecture changes in the relevant document and decision log.

## 3. Validation order

1. Formatting and static analysis.
2. Targeted unit tests.
3. Integration tests.
4. Sanitizers/fuzz tests for native parsers and memory-sensitive paths.
5. Build for each affected target.
6. GPU/render golden tests.
7. Physical-device validation for hardware-specific claims.
8. Full relevant regression suite.
9. Diff review and documentation review.

Do not claim a platform is verified based on a build for another platform.

## 4. Bug workflow

1. Reproduce and capture environment/logs.
2. Add an entry to `docs/bugs-and-limitations.md`.
3. Separate confirmed root cause from hypotheses.
4. Create a minimal failing regression test.
5. Implement the smallest complete fix.
6. Run targeted and broader tests.
7. Inspect diff and check related paths.
8. Move the entry to Patched only after verification.
9. Record exact cause, fix, commit, and tests.

## 5. Research workflow

- Start from official documentation.
- Search relevant community questions, bug reports and feature requests.
- Record exact URLs and version context.
- Separate user reports from confirmed product behavior.
- Translate findings into a feature spec and acceptance tests.
- Do not copy proprietary code, assets, or user-submitted media.

## 6. Commit and handoff

Use descriptive commits scoped to a coherent change. Do not create branches or PRs unless requested or needed by the agreed repository workflow.

Before handoff:
- Update `TASK.md`.
- Record active files, current state, exact next action, and failed/pending checks.
- State what is verified and what is not.
- Do not claim background work continues after the session.
