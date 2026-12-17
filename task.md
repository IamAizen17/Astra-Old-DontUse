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
- [x] Preserve the existing metadata backup FileDocument and use a distinct LumaProjectModel for the engine domain.
- [ ] Verify the metadata backup FileDocument round-trip test in iOS Simulator CI.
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
- [x] Add initial translations and locale support for nine additional languages.
- [ ] Complete professional translation review before release.

## App shell and pages
- [x] Launch into Home and provide Home, Projects, Create, AI, and Settings dock destinations.
- [x] Add Home latest-projects section and project creation entry points.
- [x] Add project search, sorting, selection, and metadata actions.
- [x] Add Settings sections and persistent preferences.
- [ ] Complete visual QA on iPhone and iPad in portrait and landscape.
- [x] Add a vertical navigation rail for landscape layouts, including the AI page.
- [ ] Finish page-specific landscape density and spacing refinements.
- [x] Implement a global touch visualization overlay driven by the Show Touches preference.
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


## UI overhaul and product functionality (2026-12-17)
- [x] Generate unique project names using incrementing suffixes (New Project, New Project 1, ...).
- [x] Persist composition settings after creation so the next project and next app launch reuse them.
- [x] Add custom pixel dimensions to composition creation with validation and animated aspect preview.
- [x] Show the active sort mode in the Projects sort control.
- [x] Clear stale multi-selection when projects are deleted outside the Projects page; replace Delete All with Deselect All.
- [x] Add Luma project import menu and disabled After Effects Coming Soon entry.
- [x] Add consistent generated project preview thumbnails to Home and Projects.
- [x] Improve Luma Default palette contrast and move its accent toward blue.
- [x] Add Reduce Motion preference and iOS 26+ custom-theme compatibility controls.
- [x] Add About information entry.
- [x] Implement a global touch visualization overlay driven by the Show Touches preference.
- [x] Add a vertical landscape navigation rail that remains visible on the AI page.
- [x] Adapt Home project cards to a two-column landscape grid and compact its hero banner.
- [x] Adapt the AI page animation and spacing to landscape height.
- [ ] Finish page-specific landscape density and spacing refinements in Settings and the editor.
- [x] Add a compiler-gated native Liquid Glass path for iOS 26+ and frosted fallback for iOS 18+, with opaque iOS 16/17 fallback; native path still requires Xcode 26 SDK verification.
- [ ] Add reviewed translations for Igbo, Yoruba, Hausa, Hindi, Portuguese, French, Japanese, Chinese, Arabic, and other supported languages.
- [x] Implement bounded CPU and Metal GPU diagnostics, recursive app-container storage accounting, and device information.
- [ ] Add dedicated cache indexing and per-project storage breakdowns.
- [ ] Replace metadata-only project file export/import with authenticated, versioned .lumapjf packages; document the cross-device integrity threat model.
- [ ] Capture real rendered composition thumbnails when the media/render pipeline is available.
- [ ] Verify every UI and settings change on iOS 16, 18, 26, and 27 simulators and physical devices.

- [x] Replace placeholder stress-test action with bounded CPU and Metal GPU benchmark service.
- [x] Replace shallow storage estimate with recursive app-container storage accounting.
- [x] Display device model, OS, processor, memory, and thermal information from runtime APIs.
- [x] Respect Reduce Motion in the Home hero animation.

- [x] Persist custom aspect-ratio and custom-resolution dimensions across new projects and app restarts.
- [x] Validate custom composition dimensions before creating a project.
- [x] Add the full About page entry point (standalone About screen).
- [x] Add an opaque legacy dock option and a frosted material dock on iOS 18+.

- [x] Apply frosted material surfaces to shared UI panels on iOS 18+ with opaque iOS 16/17 and opt-out fallbacks.
- [x] Center the full New Composition heading independently of the close control.
- [x] Give cache-clear and backup-restore operations separate status titles.
- [x] Add regression coverage for incrementing duplicate project names.

- [x] Add language selection and stable locale identifiers for Igbo, Yoruba, Hausa, Hindi, Portuguese, French, Japanese, Simplified Chinese, and Arabic.
- [x] Enable right-to-left layout direction for Arabic.
- [ ] Complete professional translation review for all screens, alerts, menus, accessibility labels, and formatted messages in each language.


## Luma project package security
- [ ] Replace the current metadata-only JSON .lumapjf import/export with the native versioned package store and media-aware project mapping.
- [ ] Add a binary, compressed container with a versioned header, strict parser limits, SHA-256 corruption detection, and atomic writes.
- [ ] Enforce path containment, symlink rejection, media size limits, and schema validation for every imported asset.
- [ ] Design a portable authenticity/signature trust model before claiming cryptographic tamper resistance. With no password or external trust anchor, a secret embedded in the app can be extracted; obfuscation alone is not security.
- [ ] Keep anti-debugging claims out of the product until a concrete threat model and platform-safe implementation exist.

- [x] Respect both the in-app Reduce Motion preference and the system accessibility Reduce Motion setting across animated screens.


## Luma pre-editor patch set (2026-12-17)

Implementation status: checked items are in source; all new code remains pending the final iOS CI run and device QA.

### P0 - Data integrity and crash fixes
- [x] Add password-derived PBKDF2-SHA256 and AES-256-GCM encryption for portable `.lumabackup` files.
- [x] Add encrypted backup restore with authentication and legacy JSON restore compatibility.
- [x] Add codec tests for round-trip, wrong-password, corrupted-payload, and weak-password cases.
- [x] Stabilize manual toast dismissal, cancel stale auto-dismiss work, and animate compact left-entry notifications.
- [ ] Verify backup codec and toast changes in a successful iOS CI run.
- [ ] Verify backup creation, cross-device restore, wrong-password retry, and share-sheet dismissal on device.

### P1 - Core shell and composition UX
- [x] Replace single-tap touch markers with simultaneous multitouch tracking, live positions, animated ripples, and fade-out.
- [x] Widen the portrait navigation dock.
- [x] Animate page changes and respect both in-app and system Reduce Motion.
- [x] Remove the Disable Liquid Glass setting and its override path.
- [x] Make Luma Default and Dark distinct palettes; use opaque, high-contrast surfaces for Light.
- [x] Keep custom aspect ratio and custom resolution mutually exclusive in Settings and composition creation.
- [x] Default new custom aspect ratios to 16:9 dimensions (1920×1080) and animate the custom shape preview.
- [x] Add custom frame rate entry with 1–240 FPS validation and persisted defaults.
- [x] Keep Reduce Motion disabled by default.

### P1 - Projects and settings
- [x] Add Project, Presets, and Plugins tabs above project search and sorting.
- [x] Keep Project as the default tab and label Presets and Plugins as planned features.
- [x] Add concise explanations beneath settings controls and navigation rows.
- [x] Show available device storage rather than total/used device storage in Storage Management.
- [x] Add an in-app Open Source Licenses page; distinguish Apple SDK frameworks from open-source dependencies.
- [x] Add a bundled JSON release-notes source instead of hardcoded patch-note rows.
- [x] Set marketing version to 0.1.0 and baseline build to 0007, based on seven distinct successful IPA-build commits in the repository history.
- [x] Add a Luma brand mark to the project interface and About page.
- [ ] Add the final 1024×1024 PNG to `Assets.xcassets/AppIcon.appiconset` and configure XcodeGen to compile it.
- [ ] Verify that the JSON release notes are bundled and displayed in the built app.
- [ ] Verify the generated app icon in an archived IPA and on an installed device.

### P2 - Final verification and release polish
- [ ] Resolve any compiler or test failures from the final branch CI run.
- [ ] Run the complete iOS test suite and inspect the final Actions logs.
- [ ] Verify light, dark, Luma Default, and AMOLED themes on supported iOS versions.
- [ ] Verify multitouch, toast interaction, dock sizing, and page transitions on iPhone and iPad.
- [ ] Verify custom aspect ratio, resolution, and frame rate persistence across relaunch.
- [ ] Verify the app icon, About version/build display, and JSON patch notes in an IPA.
- [ ] Merge only after CI and device verification are successful.



## Whole-project audit follow-up (2026-12-17)

- [x] Audit app shell, page architecture, engine bridge, C++ ABI, project domain, timeline/commands, package store, diagnostics, localization, tests, workflows, and product documentation.
- [x] Add docs/PROJECT_AUDIT.md with severity-ranked findings and recommended implementation sequence.
- [x] Update README, Product, Roadmap, Engine Architecture, and Build documentation to reflect actual implementation boundaries.
- [x] Remove backup password UI and codec; current backup is explicitly readable JSON metadata, not encrypted.
- [x] Remove nested hard-coded dark presentation overrides so Light theme can apply consistently.
- [ ] Verify AppIcon asset compilation and final archive on GitHub Actions.
- [ ] Integrate ProjectStore with LumaProjectModel and LumaProjectPackageStore.
- [ ] Replace metadata-only .lumapjf import/export with validated, bounded, media-aware packages.
- [ ] Implement media import/decode, Metal preview, playback/seek, audio, and VideoToolbox export.
- [ ] Replace EditorWorkspaceView local placeholder state with a persistent document/session model.
- [ ] Harden package parser with strict size limits, normalized path containment, symlink rejection, integrity digests, and fuzz tests.
- [ ] Add project-library integration tests, UI tests, backup importer tests, and device QA.
