# Astra Video Editor Task Ledger

This is the durable implementation queue. Update it whenever work starts, changes scope, becomes blocked, or is verified. Do not mark planned work as complete.

## Current project state

- [x] New repository identified: `IamAizen17/Astra-Video-Editor`.
- [x] Product renamed to Astra Video Editor.
- [x] C++20 selected as the only native engine language.
- [x] Kotlin + Compose Multiplatform selected for shared application UI.
- [x] Metal selected for Apple GPU rendering.
- [x] Vulkan preferred on Android, with OpenGL ES fallback based on runtime capability detection.
- [x] Initial documentation foundation created.
- [ ] Audit the actual Aether Rendering project/repository and establish exact reusable code inventory.
- [ ] Audit the existing Aether_Editor rendering subsystem and compare it with the separate Aether Rendering work.
- [ ] Confirm final portable shader language subset and compilation toolchain.
- [ ] Confirm package extensions and schema versions before implementation.

**Status note:** The repository now contains a Kotlin Multiplatform / Compose app foundation, Android app target, generated-project iOS target specification, modular initial UI screens, and mobile CI/release workflows. The native C++ engine, media pipeline, renderer, project persistence, and editing operations are not implemented. The first clean CI run is being debugged; no IPA/APK release has yet been produced.

## P0: Research-first planning

- [ ] Research AEP binary RIFX chunk structure, versions, endianness, chunk ordering, and unknown-data preservation.
- [ ] Research AEPX XML and opaque/binary payload mapping.
- [ ] Research FFX independently: property/effect/keyframe/expression records and AE-version differences.
- [x] Receive the user's real AEP sample and record a read-only structural baseline plus SHA-256; semantic analysis and controlled fixture matrix remain open.
- [ ] Build minimal AEP fixture matrix and record parser confidence/coverage per construct.
- [x] Build the first read-only AEP structural-inspector harness with deterministic JSON output, bounded top-level parsing, and malformed-input unit tests. Recursive LIST grammars, fuzzing, AEPX, FFX, and semantic coverage remain open.
- [ ] Research AE project, composition, layer, transform, parenting, precomposition, keyframe, graph, expression, effect, mask, matte, shape, text, 3D, audio, color, preview, cache, proxy, and export behavior.
- [ ] Complete the AEP/FFX canonical model, parser architecture, lossless preservation, security, and compatibility-report specifications.
- [x] Draft the comprehensive Astra UI/UX specification, including screen inventory, navigation, AEP/AEPX/FFX import and compatibility flows, editor workspaces, timeline modes, export, diagnostics, and phone/tablet behavior (`docs/ui-ux-specification.md`).
- [x] Draft the AE-to-Astra UI interaction matrix (`docs/ae-to-astra-ui-matrix.md`).
- [x] Review official Adobe UI/workflow documentation and record UI gaps/readiness boundaries (`docs/ae-official-ui-research-review.md`).
- [ ] Review the UI/UX specification with the user and resolve research-dependent decisions before implementation.
- [ ] Complete engine/data contracts, module specifications, ADRs, and test plans.
- [ ] Review and approve Phases A-C in [Pre-Implementation Plan](docs/pre-implementation-plan.md) before engine or feature implementation.

**Acceptance:** research evidence and sample analysis are documented; UI and engine specifications are reviewed; no feature coding begins before planning sign-off.

## P0: Repository and architecture foundation

- [ ] Inspect all repository content, branches, CI, build settings, and dependency configuration after the initial documentation commit.
- [ ] Establish monorepo directory structure.
- [ ] Add CMake/Ninja native build skeleton and compiler/version policy.
- [x] Add Kotlin Multiplatform / Compose application skeleton for iOS and Android (initial code committed; CI verification pending).
- [ ] Establish C++/Kotlin bridge contracts for each platform.
- [x] Add Android/iOS app CI with shared Kotlin unit tests and platform compile checks (native C++ CI remains pending because the engine module is not yet present).
- [x] Add a manually triggered combined iOS unsigned IPA + Android signed APK release workflow (app targets and packaging steps committed; first clean release validation remains open).
- [ ] Add formatting, lint, sanitizers, dependency audit, and secret scanning.
- [ ] Create architecture decision records for graphics, shader compiler, media stack, AI runtime, and project storage.

Acceptance: clean checkout builds the smallest native library and app shells on CI for supported platform targets; no feature is represented as implemented until a working test proves it.

### Pre-implementation gates

- [ ] Complete Gate 0 platform proof from [Pre-Implementation Plan](docs/pre-implementation-plan.md): app shells, native bridge, Metal, Android Vulkan/GLES, and reproducible CI.
- [ ] Freeze timebase, composition/layer graph, transform spaces, property schema, render order, and command/undo contracts before dependent UI work.
- [ ] Approve project package, SQLite schema, atomic save, autosave, crash recovery, migration, asset-linking, and project-collection behavior.
- [ ] Define color/alpha semantics, audio sample-time model, media timestamp normalization, and preview/export consistency.
- [ ] Define capability registry and performance budgets for GPU, memory, codecs, AI, thermal state, and storage.
- [ ] Establish dependency/license inventory and security review for decoders, codecs, fonts, models, and shader/compiler tools.
- [x] Reconcile release workflow with product target: unsigned iOS IPA packaging and signed Android APK; no Apple signing prerequisites are used.
- [ ] Configure the production Android keystore secrets and run the combined release workflow.
- [ ] Create representative test projects and golden media fixtures before implementing the compositor and timeline.

Do not begin full feature implementation until Gate 0 and the core contracts have owners, tests, and documented decisions.

## P1: Native core and project model

- [ ] Implement typed engine errors, logging, diagnostics, cancellation, and task scheduling.
- [ ] Implement project, asset, composition, layer, property, effect, and keyframe domain models.
- [ ] Define rational frame-rate/timebase and integer tick representation.
- [ ] Define versioned serialization and schema migration policy.
- [ ] Implement SQLite-backed project database with WAL, foreign keys, transactions, and recovery.
- [ ] Define `.astraproject` package layout and safe import/export.
- [ ] Add fuzz tests for project/package parsing and migration tests.

Acceptance: project round-trip, crash-recovery, migration, malformed-input, and data-integrity tests pass.

## P2: Rendering foundation

- [ ] Audit Aether Rendering and Aether_Editor for proven reusable code.
- [ ] Define renderer abstraction and resource lifetime model.
- [ ] Implement Metal backend.
- [ ] Implement Android Vulkan backend with runtime feature detection.
- [ ] Implement OpenGL ES fallback only for supported Android capabilities.
- [ ] Define shader language subset, resource bindings, compiler pipeline, and diagnostics.
- [ ] Implement texture/resource pools, fences, command submission, and GPU memory-pressure handling.
- [ ] Implement render graph, compositor, transforms, alpha, blend modes, and color management.
- [ ] Implement preview scheduler, bounded frame cache, cancellation, stale-result rejection, and adaptive preview resolution.
- [ ] Add deterministic offscreen rendering tests and backend conformance tests.

Acceptance: same test composition renders deterministically within documented tolerances on each supported backend; no resource lifetime violations under stress.

## P3: Media engine

- [ ] Implement media probing and import pipeline.
- [ ] Build a normalized device/encoder capability registry covering codec, profile/level, dimensions, frame rate, bitrate, color format, and audio support.
- [ ] Enforce the UHD 4K product ceiling on iPhone and device-capability-derived limits on iPad/Android.
- [ ] Validate 120 FPS composition/export combinations independently from real-time preview capability.
- [ ] Distinguish container, demuxer, decoder, encoder, and muxer support in the format registry.
- [ ] Integrate VideoToolbox and MediaCodec adapters.
- [ ] Add software decode fallback with explicit codec/license review.
- [ ] Implement image, video, audio, and sequence sources.
- [ ] Implement proxies, thumbnails, waveform generation, and metadata cache.
- [ ] Implement frame-accurate seeking and timestamp normalization.
- [ ] Add cancellation, corrupted media, variable frame rate, and memory-pressure tests.

## P4: Composition and timeline

- [ ] Implement composition graph and nested compositions.
- [ ] Implement layer types: footage, audio, image, text, shape, solid, adjustment, null, camera, light, and precomposition.
- [ ] Implement layer ordering, parenting, visibility, solo, lock, labels, markers, and work area.
- [ ] Implement trims, in/out points, stretch, time remap, split, move, reorder, duplicate, and precompose.
- [ ] Implement masks, track mattes, blending, and adjustment-layer semantics.
- [ ] Implement timeline zoom/scroll, frame ruler, selection, snapping, multi-select, and touch gestures.
- [ ] Implement deterministic composition evaluation.

Acceptance: large multi-layer test projects can be edited, saved, reopened, and evaluated without timeline drift or data loss.

## P5: Animation and graph editor

- [ ] Implement typed animatable properties and auto-keyframing.
- [ ] Implement temporal interpolation: hold, linear, Bezier, and supported ease variants.
- [ ] Implement spatial interpolation and motion paths.
- [ ] Implement value graph and speed graph.
- [ ] Implement Bezier handles with speed/influence semantics where supported.
- [ ] Implement copy/paste, roving keys, keyframe selection, snapping, and time remapping.
- [ ] Implement expression evaluation only through a sandboxed, resource-limited runtime.
- [ ] Implement audio automation and keyframe-aware property editing.

Acceptance: frame-accurate deterministic keyframe evaluation, graph editing, serialization, and interpolation regression tests pass.

## P6: Effects and plugin system

- [ ] Create the versioned `.astraeffect` manifest and package validator.
- [ ] Define parameter types, defaults, units, ranges, keyframe support, and serialization.
- [ ] Implement isolated effect discovery/loading so one invalid package cannot disable other effects.
- [ ] Implement effect stack ordering, enable/disable, bypass, reset, presets, and adjustment layers.
- [ ] Implement portable shader compiler and backend-specific variants.
- [ ] Research and implement effects in priority order with reference tests.
- [ ] Add CPU/GPU parity tests and effect failure isolation tests.

Acceptance: package validation, parameter schema, effect ordering, failure isolation, and representative visual tests pass.

## P7: Masks, shapes, text, 3D and tracking

- [ ] Masks, path editing, feather, expansion, inversion, tracking and animated masks.
- [ ] Vector shape layer hierarchy, path operators, fills, strokes, gradients and trim paths.
- [ ] Text engine, typography, paragraph layout, animators and text-on-path.
- [ ] 3D transforms, cameras, lights, depth, materials and supported import formats.
- [ ] Motion tracking, stabilization, object tracking, roto/segmentation and matte refinement.
- [ ] Document unsupported or approximated desktop-only capabilities.

## P8: Audio and export

- [ ] Dedicated audio DSP graph and real-time-safe callback.
- [ ] Apple and Android audio output adapters.
- [ ] Audio layer timing, mixing, effects, automation, waveform and synchronization.
- [ ] Dedicated export scheduler sharing composition semantics with preview.
- [ ] Hardware encoder capability detection and software fallback.
- [ ] Add capability-gated MP4/MOV/WebM containers and investigate MKV as a later target.
- [ ] Add capability-gated H.264/AVC, H.265/HEVC, VP9, AV1, and conditional ProRes encoding.
- [ ] Add AAC/PCM baseline audio encoding and investigate Opus/ALAC where encoder/muxer support exists.
- [ ] Implement validated bitrate presets, custom bitrate entry, VBR/CBR/quality modes, and codec-specific bounds.
- [ ] Add Quick Export and Advanced Export flows, estimated file size, render queue, and export history.
- [ ] Render queue, pause/resume/cancel, progress, retry and failure diagnostics.
- [ ] Export validation for frame count, timestamps, audio sync, color, alpha and metadata.

## P9: AI runtime and AI features

- [ ] Define `.astramodel` package manifest, integrity, provenance and licensing metadata.
- [ ] Integrate ONNX Runtime with GPU-first provider negotiation and CPU fallback.
- [ ] Implement capability tiers that can disable all AI functionality on unsupported/low-resource devices.
- [ ] Add Core ML and NNAPI acceleration where supported and measured.
- [ ] Add XNNPACK/CPU fallback and quantized model support.
- [ ] Add AI provider fallback, capability-tier, and AI-disabled-mode tests.
- [ ] Implement memory budget, model lifecycle, cancellation and thermal adaptation.
- [ ] Prioritize segmentation, tracking, rotoscoping, object removal, upscaling and AI-assisted editing.
- [ ] Add model output validation, privacy controls and offline-first behavior.

## P10: Mobile application UX

- [ ] Home overview with a dedicated Projects tab listing all saved projects, plus search/sort/filter and project management.
- [ ] New Composition page with device-aware resolution and frame-rate choices, targeting up to UHD 4K/120 FPS where supported.
- [ ] Composition workspace and preview.
- [ ] Professional multi-layer timeline.
- [ ] Property inspector and contextual panels.
- [ ] Effects browser, stack and parameter inspector.
- [ ] Graph editor and keyframe workspace.
- [ ] Media, shape, text, mask, 3D, tracking, audio, AI and export workspaces.
- [ ] Phone/tablet, portrait/landscape, accessibility and touch-gesture validation.

## P11: Device validation and release

- [ ] Build a repeatable benchmark suite with cold/warm cache scenarios.
- [ ] Benchmark 4K and high-frame-rate export combinations on representative iPhone, iPad, and Android devices.
- [ ] Record encoder capability tuples and actual output metadata for each validated device/codec combination.
- [ ] Test Infinix Hot 10 Play (4 GB, Helio G25 / PowerVR GE8320) as the low-end baseline, subject to ABI/OS verification.
- [ ] Test Infinix Note 8i (Helio G80 / Mali-G52 MC2).
- [ ] Test Samsung Galaxy S8 (Snapdragon 835 / Adreno 540).
- [ ] Test iPhone 11 (A13, 4 GB).
- [ ] Validate memory pressure, thermal behavior, background/foreground, interruptions, and long sessions.
- [ ] Run security, crash, export, and project-recovery audits.
- [ ] Publish only features that meet documented acceptance criteria.

## Release automation

- [x] Add `.github/workflows/mobile-release.yml` with `workflow_dispatch` only.
- [ ] Add Android signing secrets and verify the signed APK after the Android app target exists.
- [x] Change iOS packaging to the agreed unsigned IPA flow with no Apple signing secrets.
- [ ] Verify generated Xcode project, iOS app compilation, and unsigned IPA packaging on macOS CI.
- [ ] Run the combined release workflow against a real app build and validate installation on physical devices.

## Current UI priority (11 December 2026)

**Active scope:** Home, Projects, Assets, and Settings. These four app-level destinations take priority over all timeline and editor-workspace work.

- [ ] Refine Home into a compact, project-first dashboard with clear create/resume actions and recent project states.
- [ ] Build the Projects library presentation and its search, sorting, filtering, and project-management interaction states. Keep unsaved/session-only state explicit until persistence exists.
- [ ] Build Assets as a navigable library for media, effects, AI models, and plugins, with accurate empty, unavailable, loading, and error states. Do not claim import or package management before adapters exist.
- [ ] Build Settings as a categorized, accessible preference surface. Only expose controls that are backed by real state or clearly mark pending platform/engine integrations.
- [ ] Extract reusable page-level components and state models rather than duplicating screen-specific implementations.
- [ ] Validate all four destinations on Android and iOS, including small-phone and tablet layouts, accessibility semantics, and navigation state.
- [ ] Audit and test the four-page scope before starting timeline implementation.

**Explicit deferral:** Timeline layout, timeline interactions, graph editor, keyframes, and timeline-engine changes are deferred until Home, Projects, Assets, and Settings are reviewed and accepted. Do not spend the active UI sprint on timeline work.

**Visual direction:** After Effects Mobile-inspired, dark, compact, technical, and project-first. Use restrained accents, neutral surfaces, compact typography, thin separators, and consistent 4–8 dp radii/8 dp spacing. Avoid oversized promotional cards, excessive decoration, gradients, and purple-heavy styling.

## Active work item

**Current focus:** Initial modular Compose UI and mobile app targets are implemented in `composeApp`, `androidApp`, and `iosApp`. Home, New Composition, and a responsive Editor shell are connected; media-backed layers and native engine operations remain gated. See [UI Module Architecture](docs/ui-module-architecture.md).

**Parallel research dependency:** Phase A remains open. The supplied AEP fixture still needs a reproducible full extraction, semantic decoding, controlled fixture comparisons, and independent parser review. Keep AEP/FFX-specific UI behavior conditional until evidence is available.

**Sequence:** Complete Phase A research and Phase B UI review, then Phase C engine/data contracts. Do not begin feature or engine implementation until Phases A-C are reviewed and approved.

**Later, before renderer implementation:** Audit the actual Aether Rendering codebase and the existing Aether_Editor rendering subsystem. Record repository identity, commit/ref, source paths, dependencies, licenses, test evidence, portability, and a reuse/port/rewrite decision for each component in `docs/rendering-reuse.md`. Do not begin a speculative renderer rewrite before this audit.

## UI/UX research update (11 December 2026)

- [x] Extend the UI/UX specification with contextual Properties vs full Timeline, layer switches/labels/shy semantics, workspace persistence and viewer locking, guide/overlay behavior, preview profiles/cache states, keyboard command discovery, iPad multi-input, multitasking, gesture alternatives, and accessibility sizing.
- [x] Extend the AE-to-Astra interaction matrix with the newly researched workflows and platform requirements.
- [x] Record Adobe Help Center and Apple Human Interface Guidelines sources and limitations in the official UI research review.
- [ ] Review and approve the expanded UI/UX requirements; research documentation is not product approval.
- [ ] Convert approved requirements into component, interaction-state, and UI-to-engine contracts.
- [ ] Keep real editing operations, preview/cache semantics, import compatibility, and export guarantees gated on Phase A evidence and Phase C engine contracts.


## UI implementation sprint

- [x] Add modular shared Compose UI packages for app routing, models, theme tokens, reusable components, and screens.
- [x] Add Home empty state and New Composition form with format presets and validation.
- [x] Add initial Editor workspace with composition settings, layer creation/selection, and honest preview-unavailable state.
- [x] Add common unit tests for composition validation and format presets.
- [x] Add Android app module and iOS SwiftUI host for the shared Compose controller.
- [x] Replace the signed-iOS release scaffold with unsigned IPA packaging and retain signed Android APK output.
- [x] Add separate Android/iOS build validation workflow.
- [ ] Resolve first CI failures and obtain passing Android unit/build and iOS compile jobs.
- [ ] Validate signed APK generation after Android keystore secrets are configured.
- [ ] Validate unsigned IPA package from the generated Xcode project.
- [ ] Run a full final source/workflow audit and verify artifacts in a clean CI run.

**Current implementation boundary:** UI foundation only. Native rendering, project persistence, media import, preview playback, timeline editing, animation, effects, and export remain unimplemented and must not be represented as available functionality.

**Next action:** finish the current Android release-signing CI check, obtain a passing macOS XcodeGen/build/unsigned-IPA run, then validate the latest UI revision and expand the editor inspector and import flow.


## Mobile CI observations (11 December 2026)

- [x] Android SDK setup now installs explicit supported packages rather than the removed legacy `tools` package.
- [x] Android shared unit tests and debug APK build passed on commit `9a49e7e76b7b4939e9f33149b87e15503ba53d3a`.
- [x] Kotlin JVM target configuration migrated to typed `compilerOptions`.
- [x] Numeric composition fields now use Compose keyboard options; a subsequent CI compile passed after correcting the import.
- [x] Verify ephemeral release APK signing in CI; `:androidApp:assembleRelease` and `apksigner verify` passed on commit `6f9fab58dee833b042d0b5affe2c078e6b346f8a`.
- [ ] Verify XcodeGen project generation and unsigned IPA packaging on macOS.
- [ ] Run the complete combined release with the user's persistent Android keystore secrets.


## UI redesign pass (11 December 2026)

- [x] Inspect the documented Astra app mark and brand sheet before UI changes.
- [x] Align shared Compose colors with the documented violet/near-black identity.
- [x] Add Home Overview/Projects navigation plus Assets and Settings destinations with honest unavailable states.
- [x] Redesign the new-composition form and the initial editor workspace presentation.
- [x] Add Android adaptive launcher icon resources sourced from the documented mark.
- [x] Add an iOS AppIcon asset source and generate its square 1024px image during the macOS Xcode build.
- [x] Run Android unit tests and debug APK build on CI; inspect the resulting APK resources (run 57, commit `62635d5591f8530557f2eb714610b2dcc2d9898c`).
- [ ] Verify XcodeGen, iOS asset catalog compilation and unsigned IPA packaging on macOS CI (job is queued; not yet verified).
- [ ] Review the updated UI on a physical Android device and adjust spacing/contrast based on the actual display.

**Scope boundary:** this pass improves the UI shell only. Project persistence, media import, preview rendering/playback, editing operations, effects, keyframes and export remain unavailable until their native services are implemented.


## Follow-up UI and build-stability pass (11 December 2026)

- [x] Add a dedicated Projects destination instead of keeping project browsing nested inside Home.
- [x] Add session-only project search and truthful in-memory/not-saved states.
- [x] Keep route ownership in AstraApp and presentation in isolated screen modules.
- [x] Remove the duplicate Home Overview/Projects segmented navigation.
- [x] Serialize CI validation per branch and cancel superseded commits so stale builds cannot race the latest revision.
- [ ] Verify latest Android tests, debug/release APK builds, and APK signatures after this change.
- [ ] Verify latest XcodeGen generation, iOS compilation, and unsigned IPA packaging after this change.
- [ ] Complete final UI/source/workflow audit and update the defect ledger with verified results.

**Current build observation:** Commit `0191b92285c78d00fe0721794c82490ac37c627e` has a passing Android validation job, including common unit tests, debug APK assembly, ephemeral release APK assembly, and signature verification. Its iOS job is still running. Earlier Android and iOS failures were both caused by a missing `verticalScroll` import in `EditorPanels.kt`; the import is present in the current source and the latest Android job passes. iOS verification is pending.


## Editor inspector increment (11 December 2026)

- [x] Replace the selected-layer placeholder status with a reusable LayerInspectorPanel.
- [x] Support editing and applying a layer's display name through immutable UI-state updates.
- [x] Keep inspector presentation in components and mutation ownership in AstraApp.
- [ ] Verify Android and iOS compilation plus common unit tests for the inspector increment.
- [ ] Add regression tests for layer metadata operations as the editor model/use-case layer is expanded.

**Scope:** This inspector currently edits only the session UI model's layer name. It does not imply persistence, transform editing, rendering, or native-engine integration.


## Cross-platform CI hardening (11 December 2026)

- [x] Skip Homebrew installation when XcodeGen is already available on the macOS runner.
- [x] Verify the XcodeGen executable/version before project generation.
- [x] Add explicit Android, iOS and XcodeGen installation timeouts to prevent indefinitely occupied CI jobs.
- [x] Record the shared timeline compile failure and its Android/iOS diagnostic evidence in the bug ledger.
- [ ] Verify the latest shared UI and layer-inspector code on Android and iOS.
- [ ] Verify unsigned IPA packaging and signed release APK from the final revision.


## iOS AppIcon build repair (11 December 2026)

- [x] Trace Xcode exit 65 to the AppIcon asset catalog rather than Swift/Kotlin compilation.
- [x] Add one reusable macOS icon-preparation script with strict 1024x1024 output validation.
- [x] Move the original non-square icon source out of the compiled AppIcon asset set.
- [x] Reuse the preparation script from the XcodeGen pre-build phase, validation workflow and release workflow.
- [ ] Verify AppIcon compilation, iOS app linking and unsigned IPA packaging on the corrected revision.
- [ ] Verify Android tests/build remain green on the corrected revision.

**Known failure evidence:** Xcode 16.4 reported an AppIcon image of 967x1024, an unassigned source image, and no applicable AppIcon content. The corrected script creates the exact image referenced by Contents.json and fails early if it cannot prove 1024x1024 dimensions.


## Compose Multiplatform iOS SDK compatibility repair (11 December 2026)

- [x] Trace the latest iOS exit 65 beyond Kotlin compilation and XcodeGen to the final app linker.
- [x] Confirm `CMPLayoutRegion.o` references `UIViewLayoutRegion` while the runner selected Xcode 16.4 / iOS 18.5 SDK.
- [x] Confirm Compose Multiplatform 1.11.1 requires the iOS 26 SDK for this UIKit integration symbol.
- [x] Update validation and manual release workflows to select an installed Xcode 26 toolchain explicitly.
- [x] Keep the iOS 16.0 deployment target unchanged; SDK selection does not itself change the minimum OS version.
- [ ] Verify iOS arm64 framework/app link and unsigned IPA packaging on the new SDK.
- [ ] Re-run Android common tests, debug/release builds and signature checks after workflow changes.
- [ ] Complete final source/workflow audit and update defect status only after green CI evidence.

**Evidence:** Workflow run `48872626804` passed Android unit tests, debug/release APK assembly and `apksigner` checks. Its iOS job failed only at final link with `_OBJC_CLASS_$_UIViewLayoutRegion` after XcodeGen and AppIcon validation had passed. The runner used Xcode 16.4 / iOS 18.5 SDK; the project uses Compose Multiplatform 1.11.1. The workflow now chooses Xcode 26, which provides the required iOS 26 SDK.


## Session layer management increment (11 December 2026)

- [x] Add explicit enable/disable controls to the selected-layer inspector.
- [x] Add a confirmation step before deleting a layer from the active session.
- [x] Move layer enable/disable and removal into pure, independently testable model operations.
- [x] Replace list-size-derived layer IDs with a monotonic session counter to prevent duplicate IDs after deletion.
- [x] Add common unit tests for layer toggling, deletion, and unknown-ID no-op behavior.
- [ ] Verify Android and iOS compilation plus the complete common unit-test suite on CI.

**Scope:** Layer operations update only the current in-memory UI session. They do not claim project persistence, renderer visibility, or undo/redo support. The implementation is committed in `6f290e69512e9528ce8a5d29a9dbfcff9f3d420f`; cross-platform CI verification is pending.
