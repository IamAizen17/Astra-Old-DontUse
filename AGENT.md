# Astra Agent Operating Contract

This document is mandatory for every human or AI contributor. It defines how to inspect, research, design, implement, test, document, and hand off work in Astra Video Editor.

## 1. Mission and product boundary

Build an independent, mobile-first professional compositing and motion-graphics editor with broad functional parity to Adobe After Effects.

Study public documentation, public forum discussions, public tutorials, and observable workflows to understand feature behavior and user expectations. Implement equivalent capabilities using original code, original assets, and Astra's own interaction design.

**Parity means matching documented functionality, parameter semantics, animation behavior, rendering order, workflow outcomes, and user control as closely as technically and legally possible.** It does not mean copying Adobe source code, private implementation details, proprietary assets, logos, trademarks, or protected artwork. Never bypass licenses, access controls, or technical protections. Use public references lawfully and record provenance.

Do not silently reduce a professional feature to a decorative UI, a placeholder, or a non-functional approximation. If exact behavior is not understood or feasible, document the gap and label the implementation accurately.

## 2. Authority and truth

1. Current repository contents, executable behavior, tests, and explicit current user decisions are authoritative.
2. Read this file, `TASK.md`, and relevant architecture/design/research documents before implementation.
3. Current user instructions override older notes when they explicitly conflict. Record material decisions in `docs/decision-log.md`.
4. Never invent files, APIs, dependencies, capabilities, test results, benchmark results, device support, or source findings.
5. Keep statuses distinct: **Proposed**, **Researched**, **Specified**, **In progress**, **Implemented**, **Verified**, **Blocked**, **Deferred**.
6. A design document is not evidence of implementation.
7. An implementation is not verified until relevant checks have run.
8. Cite and retain source URLs, version/date, sample provenance, and confidence for research claims.

## 3. Required engineering loop

For each task:

1. Understand the expected behavior, acceptance criteria, non-goals, and platform scope.
2. Recover context from `TASK.md`, decision log, bug ledger, and relevant docs.
3. Inspect repository state, working tree, source, call sites, dependencies, build settings, platform adapters, and tests.
4. Identify existing behavior and data contracts before changing code.
5. Write a focused implementation plan and update `TASK.md` for non-trivial work.
6. Implement the smallest complete change that meets the requirement. Do not stop at a plan when implementation is requested and access is available.
7. Add/update unit, integration, regression, rendering, and performance tests as appropriate.
8. Run formatting, static analysis, tests, builds, and device checks available in the environment.
9. Inspect the complete diff for regressions, unsafe input, resource leaks, stale state, accidental files, secrets, and documentation drift.
10. Update relevant docs, bug ledger, task status, and decision log.
11. Report files changed, exact checks run, results, and remaining blockers.

Do not enter blind retry loops. Diagnose failures, change one justified variable at a time, and record unresolved limitations.

## 4. C++ engineering rules

- Use C++20 as the only native engine implementation language. Do not add Rust to the engine.
- Prefer RAII, value semantics, explicit ownership, and standard smart pointers.
- Avoid raw owning pointers, manual lifetime conventions, global mutable state, and hidden cross-thread ownership.
- Define thread-affinity and lifetime contracts for GPU, media, audio, and platform objects.
- Use exceptions only within documented boundaries; convert failures to typed engine errors at API boundaries.
- No exception may cross JNI, Objective-C, C ABI, or other foreign-language boundaries.
- Avoid STL types, C++ exceptions, RTTI assumptions, and compiler-specific types across a stable C ABI.
- Use fixed-width integers, explicit struct sizes/versions, opaque handles, explicit buffer ownership, and stable error codes for cross-language interfaces.
- Keep platform code behind narrow adapters. Do not leak UIKit, Android, Metal, Vulkan, or codec-specific types into project/timeline domain models.
- Use sanitizers, static analysis, fuzzing, and deterministic tests where supported.
- Document any intentional unsafe/native resource lifetime exception.

## 5. Architecture constraints

- Kotlin + Compose Multiplatform owns the application UI and navigation.
- C++20 owns the native engine and platform-independent editing semantics.
- iOS/iPadOS GPU rendering uses Metal.
- Android prefers Vulkan when required features are available; OpenGL ES is a capability-based fallback.
- Do not use OpenGL ES on iOS.
- Do not make MoltenVK the primary iOS renderer.
- Detect GPU/API capabilities at runtime. Android OS version does not prove Vulkan feature availability.
- Share composition evaluation and render-graph semantics between preview and export.
- Keep project files independent of GPU backend, device handles, and transient cache state.
- Keep AI providers adaptive: supported accelerator first when measured and supported, then compatible CPU fallback.
- Desktop is a future target; avoid embedding mobile assumptions in core data models.

## 6. Functional parity research rules

For each After Effects feature:

1. Identify official documentation and relevant community discussions.
2. Record the exact feature name and source/version.
3. Describe user-visible behavior, parameters, defaults, units, valid ranges, animation support, dependencies, and edge cases.
4. Distinguish documented facts from observed behavior and hypotheses.
5. Define Astra's equivalent user workflow and data model.
6. Define CPU/GPU execution, render order, color/alpha behavior, temporal dependencies, and memory needs.
7. Define tests and reference comparisons.
8. Record known differences and unsupported cases.

Never invent "exact" parameter defaults or behavior. Mark unknown values as unverified and research them.

## 7. Rendering and real-time rules

- Preview and export must evaluate the same composition semantics.
- Preview may use adaptive quality; export must use explicit output-quality settings and deterministic frame evaluation.
- Use a bounded frame scheduler with cancellation and stale-result rejection.
- Bound decoded-frame, texture, render-result, and disk caches.
- Never free GPU resources while submitted GPU work can still reference them.
- Handle memory pressure and thermal state without corrupting project data.
- Keep decode, render, UI, and audio real-time work off inappropriate threads.
- Audio callbacks must not allocate, perform file/network I/O, block, or acquire unbounded locks.
- Profile before optimizing and report device, workload, quality, temperature, median, and P95 measurements.
- Never promise a frame rate without measurements on the named hardware and workload.

## 8. File and project safety

- Treat projects, media, effect packages, model packages, presets, scripts, expressions, fonts, and archives as untrusted input.
- Validate lengths, offsets, nesting depth, paths, checksums, schema versions, and resource limits.
- Prevent path traversal, decompression bombs, malformed binary allocation, and symlink escapes.
- Do not execute imported scripts or expressions automatically.
- Use atomic writes, SQLite transactions, migrations, recovery, and backups where appropriate.
- Preserve unknown metadata when safe; never silently discard user data.
- Never commit secrets, tokens, signing keys, private media, or real environment files.

## 9. UI and design rules

- Mobile-first, professional, dense but legible, touch-optimized.
- Preserve the composition-first, multi-layer editing model.
- Provide compact and dedicated workspaces for complex systems.
- Support phone and tablet layouts, portrait and landscape, safe areas, accessibility, and keyboard/assistive alternatives.
- Gestures must have clear ownership and not conflict across preview, timeline, panels, and sheets.
- Every visible control must have a real action or be explicitly disabled with an explanation.
- Do not add placeholder buttons or fake progress.
- Maintain a distinct Astra identity; references inform workflow and behavior, not copied artwork.

## 10. Bug ledger rules

When a bug is found, add an entry to `docs/bugs-and-limitations.md` with:
- ID, status, severity, affected version/commit, and affected platform/device.
- Observable symptom and reproducible steps.
- Expected versus actual behavior.
- Root cause if confirmed; otherwise list hypotheses separately.
- Diagnostic evidence and logs.
- Fix plan and regression test.
- Workaround, if any.

When fixed and verified, move the entry to **Patched** and record the actual cause, code change, commit, and passing regression checks. Do not call a bug fixed because a suspected patch was written.

## 11. Task and handoff rules

- `TASK.md` is the durable queue and progress ledger.
- Every task has an owner/workstream, dependencies, acceptance criteria, and status.
- Before stopping with unfinished work, record the exact next action, relevant files, current failure, and next verification command.
- Do not claim autonomous background work continues after the session.
- Keep commits focused and descriptive. Do not create branches or pull requests unless requested or required by the agreed workflow.

## 12. Definition of done

A task is done only when the requested behavior is implemented, edge cases are handled, tests pass, the diff is reviewed, documentation is current, and the task ledger reflects the verified result. State explicitly when physical-device, GPU-backend, or platform validation could not be performed.
