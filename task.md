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
- [x] Remove password protection from project backups; export and restore readable JSON metadata without a password.
- [x] Add XCTest coverage for passwordless JSON backup export and restore.
- [x] Stabilize manual toast dismissal, cancel stale auto-dismiss work, and animate compact left-entry notifications.
- [ ] Verify backup creation, Files sharing, and restore on an iOS device.
- [ ] Add media-aware project backup only after the engine package store is integrated; clearly label current backups as metadata-only and unencrypted.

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


## Editor implementation plan: ordered engineering checklists (2026-12-17)

Status rule: mark a task complete only after implementation, automated tests, and applicable CI/device verification. A compiling stub, placeholder UI, or unsupported engine return value does not count as implementation.

### P0 - Project and session foundation
- [ ] Define one canonical project document/session model shared by Home, Projects, editor workspace, and package storage.
- [ ] Map each library project ID to exactly one package-store document and stable on-disk package URL.
- [ ] Replace metadata-only project open/save paths with package-store-backed create, open, rename, duplicate, move, and delete operations.
- [ ] Persist composition settings, ordered tracks, layers, source references, transforms, keyframes, editor state, and document revision.
- [ ] Add schema-versioned project/session serialization with deterministic defaults and migration tests.
- [ ] Implement atomic document writes using temporary files and replace/rename semantics; never overwrite the last valid document before the new write is durable.
- [ ] Add debounced autosave for edits, explicit save, save-on-background, and save-before-close.
- [ ] Track dirty state and save errors; expose retry and prevent silent data loss on failed writes.
- [ ] Add crash-recovery journal/checkpoint strategy with bounded journal growth and cleanup after successful checkpoint.
- [ ] On launch, discover recoverable sessions, validate them, and offer restore/discard without overwriting the last known-good project.
- [ ] Handle concurrent open sessions and stale revisions with conflict detection.
- [ ] Add tests for create/open/reopen, every persisted domain, migration, atomic-write interruption, autosave debounce, recovery, corrupted journals, and cleanup.
- [ ] Verify library counts, project metadata, and package contents remain consistent after rename, duplicate, move, delete, and restore.

### P0 - Media pipeline
- [ ] Define a typed media-asset record with stable asset ID, project-relative path, media kind, source URL/bookmark, duration, dimensions, frame rate, audio format, file size, and content fingerprint.
- [ ] Implement Photos and Files import with security-scoped URL access and deterministic copy/reference policy.
- [ ] Copy imported media into a project-managed media directory when portability is required; retain external references only with explicit relink support.
- [ ] Validate file readability, supported container/codec, duration, dimensions, frame rate, track count, and configured size limits before accepting an asset.
- [ ] Reject path traversal, symlinks, duplicate normalized paths, unsupported codecs, malformed metadata, and truncated files safely.
- [ ] Extract metadata with AVFoundation without decoding the full asset into memory.
- [ ] Decode and cache a real first video frame with cancellation, timeout, and bounded memory.
- [ ] Generate thumbnails asynchronously and persist cache keys based on asset identity and source revision.
- [ ] Add missing-media detection, relinking UI, and relink validation that preserves stable asset IDs.
- [ ] Add progress and actionable errors for import, inspection, copy, and decode operations.
- [ ] Add fixtures/tests for valid video, audio-only, image, variable frame rate, high bitrate, corrupt/truncated media, unsupported codec, large files, duplicate imports, cancellation, and relinking.
- [ ] Verify imported media survives app restart, project relocation, backup/restore, and cross-device package extraction.

### P0 - Preview vertical slice
- [ ] Implement a decoder service that produces timestamped CVPixelBuffer frames from imported video assets.
- [ ] Define frame request identity, cancellation, generation/revision, timestamp tolerance, and stale-result rejection.
- [ ] Build a Metal-backed MTKView preview surface and texture cache; do not route live preview through UIImage snapshots.
- [ ] Convert decoded pixel buffers to Metal textures with correct pixel format, color primaries, transfer function, and clean aperture.
- [ ] Render the active composition at its actual dimensions and rational frame rate.
- [ ] Implement frame-accurate seek requests with decoder repositioning, keyframe-aware decode-forward, and completion callbacks.
- [ ] Implement playback scheduling against a monotonic clock and composition timebase; drop late frames rather than accumulating latency.
- [ ] Keep preview frame delivery on the render path and guard against out-of-order frames and stale composition revisions.
- [ ] Add play, pause, step-frame, seek, scrub, and playback-end behavior with one authoritative playhead time.
- [ ] Handle app backgrounding, interruptions, memory pressure, thermal state, and decoder teardown/recreation.
- [ ] Add tests for timestamp mapping, seek accuracy, stale-frame rejection, cancellation, frame ordering, playback clock drift, and pause/resume.
- [ ] Profile preview latency, dropped frames, CPU/GPU time, and memory on the minimum supported device.

### P0 - Timeline foundation
- [ ] Define a single timeline viewport model containing center time, horizontal offset, zoom scale, visible time range, content bounds, and playhead time.
- [ ] Centralize time-to-pixel and pixel-to-time conversion; ruler, clips, keyframes, cache indicators, playhead, and graph overlays must use the same transform.
- [ ] Keep viewport pan, ruler scrub, clip selection, trim handles, and playhead movement as distinct interaction intents.
- [ ] Implement persistent ordered tracks with stable IDs, track type, visibility, lock, mute/solo, hierarchy, and collapsed state.
- [ ] Implement clip models with source in/out, timeline start, duration, playback rate, and source-bounded trim validation.
- [ ] Render track headers, ruler, clip bodies, thumbnails, audio lanes, selection, and playhead from domain state.
- [ ] Implement selection, horizontal/vertical scrolling, anchored pinch zoom, fit composition, fit selection, and playback-follow.
- [ ] Implement clip move, trim-start, trim-end, split, duplicate, delete, and snapping with transactional mutations.
- [ ] Keep trim and split operations bounded by source duration and frame-rate quantization.
- [ ] Persist viewport and track layout state separately from authoritative composition data where appropriate.
- [ ] Support rotation, iPad split view, dynamic panel resizing, and compact/expanded timeline layouts without coordinate drift.
- [ ] Add deterministic coordinate, gesture arbitration, snapping, trim-boundary, split-boundary, zoom-anchor, and viewport persistence tests.
- [ ] Verify ruler labels, clip edges, keyframes, cache bars, and playhead remain pixel-aligned at multiple zoom levels.

### P1 - Editing operations
- [ ] Implement non-destructive position, scale, rotation, anchor, opacity, and crop properties with validated units and defaults.
- [ ] Add keyframe data model with stable IDs, rational frame/time positions, interpolation mode, and typed property values.
- [ ] Implement linear, hold, Bezier/eased, and spatial interpolation with deterministic boundary behavior.
- [ ] Compile/cache property evaluators by composition revision, layer ID, and property; invalidate only affected entries.
- [ ] Add transform handles and inspector controls that read/write the same authoritative property state.
- [ ] Synchronize inspector, canvas overlays, timeline keyframe lanes, and graph editor bidirectionally.
- [ ] Add undo/redo transactions for all edits, including compound gestures and multi-selection changes.
- [ ] Validate mutations before commit and roll back invalid operations without partial state changes.
- [ ] Persist edit history/checkpoints only where recovery semantics require it; bound memory and history growth.
- [ ] Add tests for interpolation, evaluator invalidation, transform units, keyframe ordering, undo/redo, rollback, and inspector synchronization.
- [ ] Verify edits remain correct after save, close, reopen, undo, and redo.

### P1 - Audio and effects
- [ ] Implement audio asset inspection, decode, playback scheduling, mixing, and master output routing.
- [ ] Synchronize audio playback with the composition clock and video playhead without cumulative drift.
- [ ] Add audio clip trim, move, split, gain, mute, fades, waveform generation, and playback-rate handling.
- [ ] Add track mute/solo and per-clip volume automation with undo/redo and persistence.
- [ ] Define a versioned effect contract with typed parameters, defaults, validation, and deterministic evaluation.
- [ ] Implement effect stack ordering, enable/disable, parameter animation, masks, blend modes, and multi-pass scheduling.
- [ ] Use the same effect/property evaluation semantics for preview and export.
- [ ] Cache effect resources and compiled pipelines by stable effect identity and parameter/revision dependencies.
- [ ] Add CPU fallback only for effects that explicitly implement equivalent semantics; never silently substitute different output.
- [ ] Add tests for audio/video synchronization, fades, waveform bounds, effect ordering, parameter validation, cache invalidation, and preview/export parity.

### P1 - Export
- [ ] Define export settings for container, video codec, dimensions, rational frame rate, bitrate/quality, audio codec, and color metadata.
- [ ] Implement deterministic composition rendering using the same layer, transform, keyframe, and effect evaluation as preview.
- [ ] Implement VideoToolbox encoding with correct timestamps, pixel formats, color metadata, and audio muxing.
- [ ] Render and encode incrementally with bounded frame queues and memory backpressure.
- [ ] Add progress reporting based on completed composition time and encoding state.
- [ ] Implement cancellation that stops render, decode, encode, and mux stages and cleans temporary output safely.
- [ ] Write to a temporary destination and atomically finalize only after successful container validation.
- [ ] Validate output duration, dimensions, frame rate, codec, audio presence, readability, and expected file size.
- [ ] Handle insufficient storage, encoder failure, backgrounding, thermal pressure, and destination permission errors.
- [ ] Add golden-frame and end-to-end tests comparing preview and export output for representative compositions.
- [ ] Verify export on supported physical devices, including long, high-resolution, high-bitrate, and audio-heavy projects.

### P2 - Hardening
- [ ] Add signposts and profiling for import, decode, preview, timeline interaction, composition evaluation, audio, effects, autosave, and export.
- [ ] Establish device-tier budgets for resident memory, decoded-frame cache, thumbnail cache, project package size, and concurrent work.
- [ ] Add memory-pressure responses that release caches and reduce decode/render concurrency without corrupting document state.
- [ ] Add thermal-aware quality and scheduling policies with explicit user-visible quality state.
- [ ] Add fuzzing and adversarial tests for package manifests, media metadata, path normalization, and serialized domain models.
- [ ] Add crash-recovery, interrupted-write, disk-full, permission-loss, and process-termination tests.
- [ ] Add accessibility labels, VoiceOver order, Dynamic Type checks, contrast checks, and Reduce Motion verification across editor workflows.
- [ ] Complete localization QA for all supported languages, pluralization, formatted values, truncation, and right-to-left layout.
- [ ] Add long-session soak tests with repeated import, edit, playback, undo/redo, autosave, background/foreground, and export cycles.
- [ ] Add performance regression thresholds for seek latency, playback frame drops, timeline gesture latency, memory growth, and export throughput.
- [ ] Verify on minimum-supported iPhone hardware and iPad layouts across supported OS versions.
- [ ] Publish release exit criteria and require CI, device QA, recovery, and export validation before release.


## Creator credits and page navigation follow-up (2026-12-17)
- [x] Add optional creator name, social link, and persistent watermark metadata to new project creation.
- [x] Preserve credits in project JSON export/import and project duplication.
- [x] Keep the UI explicit that project metadata credits are not yet composited into rendered video frames.
- [ ] Add regression tests for legacy project metadata decoding, credits round-trip, and duplicate inheritance.
- [x] Drive page transition direction from source/destination tab order; verify Home→Projects, Projects→Home, Home→Settings, and Settings→Home.
- [ ] Verify Reduce Motion still disables page movement and opacity transitions.


## Editor UX follow-up (2026-12-17)
- [x] Remove toast close button and support swipe-left, swipe-right, and swipe-up dismissal.
- [x] Display enabled creator credits beneath project metadata in the Projects tab; never composite credits into video output.
- [x] Remove the editor project-settings dropdown and place composition controls behind the header settings icon.
- [x] Add editable aspect ratio, resolution, and frame rate controls and persist changes to the active project.
- [x] Rework transport controls with round play/pause, adjacent frame-step buttons, refined undo/redo controls, and a bookmark marker.
- [x] Center the zero-time ruler label under the playhead.
- [x] Replace the floating plus button with a horizontally scrollable add-category bar.
- [ ] Verify toast swipe dismissal and editor layouts with VoiceOver and Dynamic Type accessibility sizes.
- [ ] Run the iOS Simulator build and full XCTest suite; inspect logs and resolve failures.
- [ ] Verify composition changes survive project close/reopen and duplication.


## User-requested editor stability and functional vertical slice (2026-12-17)

### P0 - Immediate stability and file handling
- [ ] Remove the toast view's EnvironmentObject lookup from UIKit gesture and accessibility dismissal callbacks; inject an explicit dismissal closure from the app root.
- [ ] Make touch indicator position updates bypass implicit Core Animation interpolation and use precise touch coordinates.
- [ ] Enable multi-touch delivery on the host window while the touch overlay is attached, then restore the prior window setting when detached.
- [ ] Export a single project using a sanitized project-name filename; use Luma_Projects.lumapjf for multi-project exports.
- [ ] Name project metadata backups exactly Luma_Backup.lumabackup.
- [ ] Remove the editor's full-screen safe-area override so its top bar starts below the status bar, notch, or Dynamic Island.
- [ ] Reduce editor top-bar vertical padding and remove the disabled AI placeholder control.
- [ ] Run iOS simulator tests and verify toast swipe, accessibility dismissal, and touch tracking on physical devices.

### P0 - Real project document and session
- [ ] Connect each Projects-library record to a canonical LumaProjectModel document and a stable package URL derived from the sanitized project name.
- [ ] Save native .lumapjf packages by project name, resolve duplicate filenames deterministically, and preserve stable project IDs across rename/move operations.
- [ ] Keep Luma_Backup.lumabackup as the single user-facing metadata backup filename; make backup writes atomic and restore transactional.
- [ ] Persist composition settings, ordered tracks, layers, assets, transforms, keyframes, and editor state in the canonical document.
- [ ] Add dirty-state tracking, debounced autosave, save-before-close/background, and surfaced save failures.
- [ ] Add crash-recovery discovery, validated restore/discard flow, revision conflict detection, and bounded recovery journals.
- [ ] Add migration tests for every supported schema and interruption/corruption tests for atomic writes and recovery.

### P0 - Real layer creation and selection
- [ ] Replace EditorWorkspaceView's transient layer state with layers owned by the active project document and command engine.
- [ ] Add media-backed video, image, and audio layers plus editable text and vector/shape layers.
- [ ] Assign stable unique layer IDs and persist type-specific source and property data.
- [ ] Define deterministic insertion order, selection, multi-selection, focus, rename, duplicate, and delete commands.
- [ ] Add layer property validation and tests for identity, order, selection, undo, redo, duplicate, and deletion.

### P0 - Timeline interaction
- [ ] Render timeline tracks and clips from the canonical composition document, not placeholder rows.
- [ ] Implement clip dragging, source-bounded start/end trimming, split, duplicate, and delete as undoable transactions.
- [ ] Implement ruler scrubbing and playhead movement independently from viewport panning.
- [ ] Implement anchored pinch zoom, horizontal pan, fit composition/selection, and playback-follow.
- [ ] Implement snapping to playhead, clip edges, markers, and frame boundaries with a configurable threshold.
- [ ] Implement multi-select and track ordering while preserving stable IDs and deterministic z/order semantics.
- [ ] Add coordinate-transform, gesture-arbitration, snapping, trim-boundary, zoom-anchor, and interaction regression tests.

### P0 - Transform engine and preview manipulation
- [ ] Bind preview rendering to the active composition and selected layer.
- [ ] Implement position, scale, rotation, anchor point, opacity, and validated numeric editing through typed engine commands.
- [ ] Add direct preview manipulation with gesture arbitration that does not conflict with timeline scrolling or touch visualization.
- [ ] Group continuous drag updates into one undo transaction and restore the pre-gesture state on cancellation.
- [ ] Add transform serialization, undo/redo, coordinate-space, bounds, and persistence tests.

### P0 - Functional composition settings
- [ ] Persist exact pixel dimensions and rational FPS in the canonical project document.
- [ ] Validate custom dimensions, aspect ratio, supported frame-rate ranges, and renderer/device constraints before applying changes.
- [ ] Preserve custom settings after project reopen and schema migration.
- [ ] Update preview geometry and timeline timebase transactionally when composition settings change.
- [ ] Add settings validation, reopen, migration, and renderer-compatibility tests.

### P1 - Compact adaptive editor design
- [ ] Audit the complete editor at iPhone 11-sized portrait dimensions, landscape, iPad split view, and accessibility Dynamic Type sizes.
- [ ] Keep the top bar below system safe areas and use compact, consistent control heights without reducing essential touch targets.
- [ ] Rebalance preview, transport, timeline, and contextual panels so the timeline remains usable on short screens.
- [ ] Use compact contextual panels and avoid expanding panels that push or resize the composition preview unexpectedly.
- [ ] Verify light/dark themes, localization expansion, VoiceOver labels, and Reduce Motion behavior.

### P0 - End-to-end acceptance workflow
- [ ] Create a project, import media, add image/video/audio/text/shape layers, and verify stable IDs and insertion order.
- [ ] Move and trim clips, scrub and zoom the timeline, snap to boundaries, and multi-select layers.
- [ ] Transform a layer directly in preview and through numeric controls; verify undo/redo.
- [ ] Change custom composition dimensions and FPS, save, terminate/relaunch, and reopen with all state intact.
- [ ] Force-quit during edits and verify safe recovery without overwriting the last valid project.
- [ ] Export a rendered video and verify frame rate, dimensions, audio synchronization, and preview/export parity.
- [ ] Mark the vertical slice complete only after automated CI and physical-device verification pass.


## Editor engine integration (2026-12-17)
- [x] Introduce an editor session that owns the validated project document, selection, playhead, transactional editing engine, and autosave scheduling.
- [x] Connect initial shape, text, audio, and video layer creation to persistent domain layer commands rather than temporary view-only layer structs.
- [x] Connect editor layer selection to stable project layer UUIDs.
- [x] Connect layer duplication, deletion, Undo, and Redo controls to editing commands.
- [x] Flush the current project session to autosave storage when the editor closes.
- [ ] Add real image/video/audio file import, security-scoped resource handling, asset registration, and relinking before enabling media-backed layer creation.
- [ ] Add a rendered preview and editable shape/text payloads; a layer row alone is not a rendered layer.
- [ ] Add timeline clip geometry, drag-to-move, source-bounded trim handles, scrubbing, pinch zoom, pan, multi-selection, and snapping.
- [ ] Add transform anchor-point support, preview manipulation, numeric controls, and transactional transform gestures.
- [ ] Make composition setting edits update the canonical composition model and reject incompatible renderer settings.
- [ ] Add explicit project-session save/reopen, crash-recovery choice, dirty-state UX, and schema migration fixtures for editor-created documents.

- [x] Add persistent anchor-point properties with backward-compatible decoding and transactional composition-settings updates.
- [x] Add deterministic frame snapping primitive with nearest-candidate and threshold behavior.

- [x] Add timeline ruler scrubbing, pinch zoom, clip drag-to-move, trim handles, and frame-boundary snapping interactions to the editor timeline.
- [ ] Verify timeline gestures under simultaneous touch, scrolling, and accessibility input; implement robust pan gesture arbitration and multi-selection.

- [x] Import local image, video, and audio files through security-scoped file selection; copy sources into app-owned media storage and register unique project assets in the same transaction as their layers.
- [ ] Add media duration probing, thumbnail/preview decoding, audio waveform generation, relinking UI, and source metadata validation.

- [x] Make multi-layer duplicate/delete atomic transactions and apply preview position drags as one undoable operation.
- [x] Apply anchor-point coordinates to preview scale and rotation transforms.

- [x] Persist project renames through the project command engine and include them in autosave history.
- [x] Add custom composition dimensions and custom FPS entry with numeric validation and persistent canonical settings.


## Rendering and full editor implementation (2026-12-17)

### GPU media pipeline
- [x] Add a Metal render pipeline for texture-backed layer compositing and transform uniforms.
- [x] Add CVPixelBuffer-to-Metal-texture bridging through CVMetalTextureCache.
- [x] Add AVFoundation media inspection and video frame decoding with Metal-compatible pixel buffers.
- [x] Add AVPlayer-based audio playback service and bounded RMS waveform envelope analysis.
- [ ] Connect decoded image/video frames to the editor preview and timeline playback clock.
- [ ] Implement a frame cache, decoder reuse, cancellation, and bounded memory eviction.
- [ ] Implement GPU waveform drawing and audio/video synchronization.
- [ ] Implement GPU-native shape rasterization, text rendering, blend modes, masks, and effects.
- [ ] Replace the unsupported C++ ABI media entry points with the production engine bridge.
- [ ] Verify frame pacing, memory pressure, thermal behavior, and playback on physical iPhone 11 hardware.

### Editable layer content
- [x] Add backward-compatible persisted text content, font, size, color, and alignment fields.
- [x] Add persisted shape type, fill, stroke, stroke width, corner radius, and polygon sides.
- [x] Add validated, undoable layer-content editing commands and session APIs.
- [ ] Add complete text and shape editing controls to the editor UI and connect them to the Metal renderer.

### Timeline, recovery, and save workflow
- [ ] Implement a centralized gesture-arbitration state machine for scrubbing, clip movement, trimming, pinch zoom, and viewport panning.
- [ ] Implement robust simultaneous multi-touch and drag-based viewport panning with interaction regression tests.
- [ ] Add a recovery decision prompt instead of silently restoring autosaves.
- [ ] Add explicit Save / Save As package workflows with media inclusion and atomic replacement.
- [ ] Add visible saved/dirty/saving/error states and recovery lifecycle tests.
- [ ] Validate composition dimensions, frame rate, pixel format, and memory budget against actual renderer capabilities before playback/export.

Status: initial GPU/media services and persistent editable layer models are in source. Preview integration, full shape/text rendering, gesture arbitration, save/recovery UI, C++ bridge, CI verification, and physical-device validation remain incomplete.


## Editor rendering, playback, and persistence follow-up

### GPU and media
- [x] Wire active image, video, text, and shape layers into the Metal preview compositor.
- [x] Reuse a stateful AVAssetReader for sequential frame requests; wrap decoded BGRA pixel buffers as retained Metal textures.
- [x] Add AVPlayer-backed multi-track audio playback tied to the editor transport clock.
- [x] Add a Metal compute kernel for chunked RMS waveform analysis and show generated waveforms on audio clips.
- [x] Add size-aware layer transforms and Metal device texture/memory capability checks.
- [ ] Replace AVAssetReader scrubbing with AVPlayerItemVideoOutput for continuous real-time video playback and accurate host-time synchronization.
- [ ] Add Metal shape SDF rendering and glyph-atlas text rendering to eliminate per-frame CPU rasterization; current text/shape rasterization occurs once per content revision before GPU composition.
- [ ] Add bounded decoded-frame cache, cancellation propagation, and memory-pressure eviction for multi-layer 4K timelines.
- [ ] Implement GPU effects, blend modes, masks, precomposition and final export.

### Editing and persistence
- [x] Add editable text and shape sheets backed by undoable project commands.
- [x] Add timeline drag arbitration for scrub, clip movement, trim, pinch zoom, and viewport pan.
- [x] Add explicit local package save, Save a Copy sharing, and a visible Save/Saved indicator.
- [x] Prompt users to recover or discard a matching autosave rather than restoring silently.
- [ ] Add multi-touch interaction tests on device, including pinch plus pan and simultaneous clip/trim gestures.
- [ ] Add a save-location picker and conflict/overwrite confirmation for Save As.
- [ ] Add autosave completion/error status and project-library metadata synchronization from the canonical project model.
- [ ] Add full end-to-end media import, preview, audio playback, recovery, and save/restore tests on physical hardware.

### Validation
- [x] Reject project dimensions above the engine's maximum texture addressable dimension and frame rates above 240 fps.
- [ ] Run the complete macOS simulator build and XCTest suite after the integration changes.
- [ ] Profile GPU frame time, decoder latency, waveform generation, memory and thermals on iPhone 11.
