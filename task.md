# Luma Project Tasks

Updated: 2026-12-17

Status legend: [x] implemented in source; [ ] not complete. A checked implementation item is not considered verified until its required CI job passes.

## Current project state
- [x] Native iOS/iPadOS SwiftUI app foundation, minimum iOS 16.
- [x] C++20 engine skeleton and versioned C ABI.
- [ ] Real media open, seek, render, and export implementation. These media pipeline entry points still return UNSUPPORTED.
- [x] Project/composition/layer domain models, validation, stable IDs, rational frame rates, and precomposition-cycle checks (CI verification pending).
- [x] Timeline frame/time conversion, clip ranges, source-bounded trim/split, track relationships, and shared viewport coordinate mapping (CI verification pending).
- [x] Transactional layer editing commands, validation rollback, undo/redo, and commit callback for autosave integration (CI verification pending).
- [x] C ABI rational frame conversion with Swift interoperability coverage (CI verification pending).
- [x] Portable .lumapjf package with manifest, composition/layer serialization, media copying, atomic replacement, package validation, version-0 normalization hook, autosave and recovery scanning (CI verification pending).
- [ ] Real media decode, composition rendering, audio playback, and export.
- [ ] Editor workspace is a scaffold, not a completed Alight Motion-class editor.

## Build and release
- [x] Add a manually triggered unsigned iOS IPA workflow.
- [x] Set IPA artifact retention to 7 days by default.
- [x] Keep artifact retention selectable (7, 14, 30, 90 days).
- [x] Validate the generated archive app and IPA ZIP structure in the workflow.
- [ ] Verify the dedicated IPA workflow completes successfully on GitHub Actions.
- [x] Trigger unsigned IPA packaging automatically on pushes to main.
- [ ] Add a separately configured signed distribution workflow when Apple signing credentials and provisioning profiles are available.
- [ ] Verify test-only CI and dedicated IPA packaging independently on GitHub Actions.
- [x] Work around the macOS 15 CoreSimulator service initialization issue before runtime discovery; pin missing runtime installation to iOS 18.5 for Xcode 16.4.

## Build and test fixes
- [x] Restore the metadata export FileDocument wrapper and return a generated FileWrapper; the engine project model now has a separate type.
- [ ] Confirm the metadata export FileDocument round-trip test passes in iOS Simulator CI.
- [x] Install the iOS 18.5 Simulator runtime and select a compatible iPhone 16-class device type in CI (workflow verification pending).
- [x] Add project package round-trip, asset portability, malformed input, schema migration, timeline, command, and ABI regression tests (CI verification pending).
- [ ] Add FileDocument UI import/export regression coverage.
- [ ] Keep the test suite independent of simulator-only assumptions where possible.

## Localization
- [x] Add English and Spanish Localizable.strings resources.
- [x] Connect the selected language preference to SwiftUI's environment locale.
- [x] Normalize legacy stored language values (English / Español) to stable language codes.
- [x] Add tests for language-code normalization.
- [ ] Audit every remaining user-facing string in all pages, menus, alerts, accessibility labels, and editor controls.
- [ ] Add plural-aware and formatted localized messages where needed.
- [ ] Verify layout at longer translated string lengths and right-to-left readiness.
- [ ] Add more languages only after translation review.

## App shell and pages
- [x] Launch into Home and provide Home, Projects, Create, AI, and Settings dock destinations.
- [x] Add Home latest-projects section and project creation entry points.
- [x] Add project search, sorting, selection, and metadata actions.
- [x] Add Settings sections and persistent preferences.
- [ ] Complete visual QA on iPhone and iPad in portrait and landscape.
- [ ] Implement touch visualization rather than only persisting its preference.
- [ ] Implement accurate recursive storage accounting and engine-backed stress testing.
- [ ] Connect the project library and file-import/export UI to the native .lumapjf package store.

## Editor and engine
- [ ] Complete the remaining engine and editor foundation checklist in docs/EDITOR_FOUNDATION_TASKS.md.
- [x] Establish initial project, composition, layer, timebase, command, and C ABI contracts; CI verification pending.
- [ ] Implement media import, inspection, decoding, thumbnailing, waveform generation, and relinking.
- [ ] Implement composition evaluation, Metal rendering, preview frame handoff, and playback scheduling.
- [ ] Implement transforms, keyframes, interpolation, spatial paths, and graph evaluation.
- [ ] Implement audio playback, mixing, automation, and waveform services.
- [ ] Implement effect framework, compositing, masks, blend modes, text, shapes, and precompositions.
- [x] Implement atomic .lumapjf storage, autosave/recovery services, and undo/redo; CI verification pending.
- [ ] Implement VideoToolbox export and preview/export parity.
- [ ] Complete performance, memory, thermal, and stability verification on supported devices.
- [ ] Pass the foundation exit criteria before building the complete timeline/editor UI.
- [ ] Build the reference-matched editor workspace and timeline against real engine services.
- [ ] Complete end-to-end workflow: create project, import media, multi-layer edit, animate, mix audio, save/reopen, and export.

## Documentation and engineering
- [x] Add repository agent instructions in AGENT.md.
- [x] Fix editor back navigation so it dismisses the workspace.
- [x] Remove a forced unwrap from project export filtering.
- [x] Remove the invalid XcodeGen target-level resources key; localized resources are discovered recursively under the app source directory.
- [x] Correct CI documentation for simulator runtime provisioning and unsigned IPA output.
- [x] Keep this tracker updated in every implementation task.
