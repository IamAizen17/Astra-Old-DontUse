# Luma Project Audit

Audit date: 2026-12-17  
Audited ref: `luma/pre-editor-patches`  
Platform: iOS/iPadOS, minimum iOS 16  
Status: source audit completed; automated build and device verification are tracked separately.

## Executive assessment

Luma has a useful native foundation, but it is not yet a functioning video editor. The strongest implemented areas are the Swift project-domain model, rational frame-time math, timeline editing primitives, transactional editing commands, localization selection, diagnostics, and a separate directory-based `.lumapjf` package store.

The main product risk is the gap between that foundation and the visible app. The Home/Projects pages still use a lightweight metadata-only `LumaProject` model in `UserDefaults`; the engine package store and `LumaProjectModel` are not connected to those pages. The editor screen is a local-state scaffold, not an engine-backed editor. The C ABI's open, seek, render, and export functions currently return `LUMA_ENGINE_UNSUPPORTED`.

The project should prioritize a real end-to-end vertical slice over additional shell polish: create a domain project, import one supported media file, decode and present a frame, seek/play, persist/reopen, and export a correct short composition.

## Audit scope

Inspected the repository tree, XcodeGen configuration, both GitHub Actions workflows, app shell, Home and Projects pages, Settings and About pages, editor workspace, theme and glass surface code, localization resources and language selection, touch overlay, toast service, device diagnostics, Swift domain and timeline models, editing command engine, C ABI and C++ implementation, package store/autosave controller, XCTest sources, and the product/build/architecture/security/roadmap documentation.

No third-party Swift Package Manager dependencies are declared in `project.yml`; there is no `Package.swift` or checked-in `Package.resolved`. The app uses Apple SDK frameworks and the platform C++ standard library. The license screen should be rechecked against the final linked binary and any future vendored dependencies before release.

## Findings by severity

### P0 - Release-blocking product and data-integrity gaps

1. **The native media engine is still a stub.** `luma_engine_open`, `luma_engine_seek`, `luma_engine_render`, and `luma_engine_export` all return `LUMA_ENGINE_UNSUPPORTED`. The engine handle is currently empty and cancellation is a no-op. There is no VideoToolbox decode/encode pipeline, Metal compositor, playback scheduler, or audio engine integration yet.
2. **The editor UI is not connected to the engine.** `EditorWorkspaceView` owns transient local state, hardcodes 30 FPS, renders a black preview with selected-layer text, and exposes placeholder settings/export sheets. Its layer additions do not mutate a `LumaProjectModel`, and play/pause only toggles a Boolean.
3. **The visible project library and engine persistence are separate systems.** `ProjectStore` serializes lightweight `LumaProject` metadata into `UserDefaults`. It does not use `LumaProjectPackageStore`, autosave/recovery, media references, or the engine domain model. The engine package-store tests therefore do not prove the Home/Projects workflow is durable.
4. **Current project backup is metadata-only and unencrypted by design.** The password-protection implementation has been removed. The Settings backup exports a readable JSON array of project metadata to a `.lumabackup` file; it does not include media or full editor state. Anyone with the file can read and modify that metadata. Restore validates JSON decoding but does not authenticate the source. Do not describe these backups as encrypted or tamper-proof.
5. **The UI `.lumapjf` path is not a complete project package workflow.** The Projects page explicitly warns that media is not packaged; the current import/export path is still metadata-oriented. The directory package store is a separate engine foundation and must be integrated before users can rely on portable projects.

### P1 - High-priority correctness and architecture improvements

1. **Package parser hardening is incomplete.** `LumaProjectPackageStore` has relative-path and symlink checks, but it has no explicit package/document/asset byte limits, no decompression limits, and no content digest verification. Path containment currently relies on string-prefix checks. Harden path-component normalization and containment using URL/path component relationships, reject symlinks and duplicate normalized paths, enforce limits before reading, and add malformed-package/fuzz tests.
2. **Project metadata reports a fake size.** `LumaProject.estimatedSize` always returns `0 KB`. It should be removed or computed from real project/media storage after the package integration is complete.
3. **Import/export wording can overstate functionality.** The UI offers “with media” and “without media” options while explicitly saying media packaging is not implemented. Keep the limitation visible until the actual media package path exists; then replace the metadata-only implementation rather than silently changing file semantics.
4. **Theme behavior required root-level cleanup.** A hard-coded dark scheme in the app root and nested sheets prevented the Light palette from controlling system surfaces. The app root now follows the selected theme and nested editor/composer/project-form dark overrides were removed. Verify every sheet and system control on iOS 16, 18, and current iOS.
5. **Localization is structurally present but not release-complete.** Eleven language resource folders exist, but the task tracker still calls for a full string audit, professional translation review, pluralization, and longer-string/RTL QA. Arabic RTL layout should be checked across the dock, menus, timeline, and forms.
6. **The license inventory needs release-time verification.** There are no declared SPM packages today. Apple SDK frameworks are not third-party open-source dependencies. The platform-provided LLVM libc++ runtime is listed separately; verify actual linked components and notices from the final archive, and add a license entry whenever a third-party library is introduced.
7. **Automated coverage is foundation-focused.** Tests cover rational time conversion, timeline editing, model validation, command rollback/undo, package round trips, language normalization, and ABI lifecycle. There is little UI-state, project-library integration, file-importer, backup UI, performance, or media-pipeline coverage.
8. **CI does not validate every release artifact on every branch.** iOS CI runs simulator tests on branch pushes. The unsigned IPA workflow is restricted to `main` pushes and manual dispatch. Require a successful simulator test and a separate unsigned archive/IPA build before release.
9. **Multiwindow touch visualization needs validation.** The touch overlay attaches to the first hosting window it sees. Validate multiple scenes, iPad multitasking, window replacement, and touch cancellation before claiming complete multiwindow support.

### P2 - Quality, scale, and maintainability

1. Split the large `AppShellView.swift` and `SettingsPage.swift` into smaller feature-focused views and coordinators after the current behavior is covered by tests.
2. Replace static palette reads from `UserDefaults.standard` with a typed observable theme environment so updates are explicit, testable, and consistent in previews and sheets.
3. Add accessibility and Dynamic Type audits for dense controls, custom dock buttons, timeline actions, and diagnostic result views.
4. Complete landscape-specific layout QA on iPhone and iPad; the current task list still records Settings/editor density work as outstanding.
5. Add a proper project storage index and per-project asset/cache accounting. Keep regenerable cache sizes separate from durable project data.
6. Add bounded frame/texture/waveform caches, memory-pressure handling, thermal adaptation, and long-session profiling before implementing complex effects.
7. Add project-store corruption recovery and migration tests. The current metadata store silently starts empty if stored JSON fails to decode; preserve the damaged payload for recovery rather than overwriting it on the next mutation.
8. Add structured diagnostics with project ID, engine revision, OS/device, and safe error context. Avoid logging media contents, user file paths, or secrets.

## Implemented in this audit pass

- Removed password prompts and password-derived encryption from the project backup flow.
- Backup now exports and restores portable JSON metadata without a password. The UI explanation explicitly states that the file is not encrypted.
- Removed the obsolete backup codec, password sheet, and codec tests.
- Added an XCTest for readable JSON backup export and restore.
- Removed hard-coded dark color-scheme overrides from the app root and nested editor/composer/project forms so the selected Light theme can apply.
- Generated a 1024×1024 icon artwork file for review. The binary PNG has not yet been committed to the app icon catalog; this remains outstanding to avoid shipping a broken asset catalog.
- Updated architecture, build, roadmap, and patch-note documentation to describe actual implementation boundaries.

## Recommended implementation order

### P0 - Make project data real and safe
1. Integrate Home/Projects with `LumaProjectModel` and `LumaProjectPackageStore`; remove the parallel metadata-only persistence path after migration coverage exists.
2. Implement a versioned, bounded, media-aware project package importer/exporter with atomic replacement, normalized path containment, symlink rejection, integrity digests, and migration tests.
3. Connect autosave/recovery and transactional command history to the active project lifecycle.
4. Add file import coordination, media inspection, thumbnail generation, and relinking.
5. Implement the first VideoToolbox decode → Metal preview → seek/play vertical slice. Keep unsupported features explicitly disabled.
6. Implement a minimal correct VideoToolbox export and compare output duration, frame count, dimensions, timestamps, and audio sync against the composition.
7. Add end-to-end tests that create, import, edit, save, close, reopen, and export a real project.

### P1 - Finish editor foundations
1. Replace local editor state with a single document/session store and engine-backed commands.
2. Implement deterministic composition evaluation, transform properties, keyframe evaluation, and playback scheduling.
3. Add AVAudioEngine playback and waveform generation.
4. Add the effect/compositing pipeline only after preview/export semantics are shared.
5. Add undo/redo transaction grouping for gestures and history memory limits.
6. Complete localization, accessibility, theme, and iPad layout QA.

### P2 - Scale and polish
1. Profile and bound CPU/GPU/memory work on older supported devices.
2. Add cache indexing, project-level storage reports, and safe cleanup.
3. Split large SwiftUI files by feature and introduce typed state boundaries.
4. Add performance regression tests, parser fuzzing, and long-session stability tests.
5. Add cloud sync only after offline package identity, conflict detection, and merge rules are defined.

## Verification status

This document records source inspection, not a successful build claim. The current branch must pass the iOS simulator workflow and a separate unsigned IPA archive workflow. Physical-device validation is still required for file-provider backup/restore, touch overlay behavior, theme presentation, memory pressure, and the editor interaction model.
