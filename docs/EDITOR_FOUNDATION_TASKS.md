# Luma Editor Foundation: Full Implementation Checklist

This is the implementation contract for building Luma into a real mobile video and motion-graphics editor. Alight Motion is the functional reference: a layer-based editor with real-time composition preview, precise timeline editing, animation, effects, audio, and dependable export. This is not a checklist for drawing a timeline-shaped UI.

## Product and engineering contract

- Platform: native iPhone and iPad app, minimum iOS 16.
- UI: SwiftUI for the application and panels; UIKit integration where gesture arbitration, scrolling, or precise touch handling requires it.
- Engine: C++20 for deterministic project evaluation, editing operations, timeline math, animation evaluation, composition planning, and render scheduling.
- Interop: versioned, opaque-handle C ABI. No C++ classes, STL types, exceptions, or ownership ambiguity cross the ABI.
- GPU: Metal. Decode/encode: VideoToolbox first. Audio device graph: AVAudioEngine. FFmpeg is a narrowly scoped compatibility fallback, not the default media pipeline.
- Device baseline: retain usable editing on older supported iPhones, including the iPhone 8 baseline. Adapt preview quality, concurrency, and cache budgets to hardware without changing project semantics or export correctness.
- Project model: non-destructive, deterministic, portable, versioned, and cloud-ready. Logical track count must not have an arbitrary product-level limit.
- UI rule: every visible control must call a real operation or be clearly marked unavailable until implemented. Never simulate engine functionality with UI-only state.
- Reference rule: use supplied visual references as the layout source of truth. Do not claim 1:1 fidelity until compared against simulator captures.

## Status convention

- [ ] Not implemented.
- [x] Implemented and verified. Do not check an item merely because a type, placeholder, stub, or UI control exists.
- Each phase must have tests and a written acceptance result before dependent phases begin.
- Keep this document and task.md synchronized as work is completed.

---

# A. Foundation and architecture

## A1. Repository and build foundation

- [ ] Confirm XcodeGen project generation is deterministic on a clean runner.
- [ ] Establish separate Debug, Release, and profiling build configurations.
- [ ] Add explicit C++ source/header organization and module ownership.
- [ ] Configure compiler warnings as errors for engine-owned code where practical.
- [ ] Add Address Sanitizer and Undefined Behavior Sanitizer test configurations for C++ tests.
- [ ] Add Thread Sanitizer coverage for supported engine concurrency tests.
- [ ] Add Swift strict-concurrency checks incrementally.
- [ ] Pin and document all third-party dependencies and licenses.
- [ ] Add dependency and license inventory.
- [ ] Add CI jobs for unit tests, integration tests, simulator build, device build, and unsigned IPA packaging.
- [ ] Preserve the seven-day default IPA artifact retention.
- [ ] Add CI artifact upload for test results, crash logs, and performance summaries.
- [ ] Make CI fail on compiler warnings that indicate ABI or concurrency risks.
- [ ] Document local and GitHub Actions build commands.

## A2. Engine boundaries and ownership

- [ ] Define the exact responsibilities of SwiftUI, Swift platform adapters, C++ core, and Metal shaders.
- [ ] Define one owner for every resource: project, composition, media source, decoded frame, texture, audio node, export session.
- [ ] Define thread affinity for every public API.
- [ ] Define synchronous versus asynchronous operations.
- [ ] Define cancellation and shutdown behavior.
- [ ] Define error domains and stable error codes.
- [ ] Define logging categories and diagnostic identifiers.
- [ ] Define memory ownership and lifetime rules for every C ABI pointer and handle.
- [ ] Ensure no exceptions cross the C ABI.
- [ ] Ensure no Swift object pointer is retained by C++ without an explicit retained-lifetime contract.
- [ ] Define engine initialization, project attachment, detach, and destruction order.
- [ ] Define behavior when the app backgrounds, suspends, terminates, or receives a memory warning.
- [ ] Add architecture decision records for major engine choices.

## A3. C ABI contract

- [ ] Publish ABI version and feature-capability query functions.
- [ ] Add ABI compatibility rules and version negotiation.
- [ ] Use fixed-width scalar types and explicit struct sizes/versions.
- [ ] Add opaque handles for engine, project, composition, media, render, and export objects.
- [ ] Add explicit create, retain/release where needed, and destroy functions.
- [ ] Add structured error retrieval with stable codes and diagnostic messages.
- [ ] Add callback registration with documented callback queue and lifetime.
- [ ] Add cancellation-token creation, cancellation, and completion semantics.
- [ ] Add ABI tests for null handles, invalid enums, invalid time ranges, stale handles, repeated destruction, and version mismatch.
- [ ] Add Swift bridge tests for all ownership and error paths.
- [ ] Remove placeholder UNSUPPORTED implementations only when their real implementation and tests are ready.

# B. Project and composition domain

## B1. Project model

- [ ] Define project identity, name, creation date, modification date, and schema version.
- [ ] Define project settings and default composition.
- [ ] Define project-level media asset registry.
- [ ] Define project-level fonts, color profiles, effect dependencies, and external resources.
- [ ] Define stable UUID identifiers for every persistent entity.
- [ ] Define deterministic serialization ordering.
- [ ] Define validation rules for imported project data.
- [ ] Define migration from every released schema version.
- [ ] Define unsupported-feature behavior for newer project versions.
- [ ] Define recovery behavior for corrupted or partially written projects.
- [ ] Add project round-trip tests and migration fixtures.

## B2. Composition model

- [ ] Define composition dimensions, frame rate, duration, pixel aspect ratio, orientation, and background.
- [ ] Represent frame rate as a rational value, not a floating-point approximation.
- [ ] Represent time using integer ticks or rational time values.
- [ ] Define composition time, source time, local layer time, and audio sample time conversions.
- [ ] Define composition color space, bit depth, and alpha mode.
- [ ] Define composition nesting and parent composition references.
- [ ] Define composition validation and cycle detection.
- [ ] Define work area and preview range.
- [ ] Define deterministic evaluation at an arbitrary composition timestamp.
- [ ] Add tests for fractional frame rates, long durations, zero duration, boundaries, and nested time mapping.

## B3. Layer model

- [ ] Define a common base layer contract and stable layer IDs.
- [ ] Support video, image, audio, text, vector shape, solid, null, adjustment, and precomposition layers.
- [ ] Define layer start time, in point, out point, source offset, stretch, and playback direction.
- [ ] Define visibility, solo, lock, mute, and shy flags.
- [ ] Define layer order independently from display names.
- [ ] Define parent-child relationships and transform inheritance.
- [ ] Define layer grouping and nested groups.
- [ ] Define layer blend mode and opacity.
- [ ] Define layer-level effects and masks.
- [ ] Define source reference and missing-source state.
- [ ] Define layer serialization, duplication, and cloning semantics.
- [ ] Add validation for invalid references, parent cycles, and out-of-range timing.

## B4. Editing command model

- [ ] Define typed commands for create, delete, duplicate, rename, reorder, trim, split, move, and property changes.
- [ ] Validate commands before mutation.
- [ ] Apply each user action as an atomic transaction.
- [ ] Support rollback if a transaction fails.
- [ ] Publish immutable change summaries to UI subscribers.
- [ ] Separate persistent document state from transient selection and panel state.
- [ ] Define batch operations for multi-select edits.
- [ ] Ensure commands can be replayed for undo/redo.
- [ ] Add deterministic command tests.

# C. Time, timeline, and coordinate primitives

These are engine/domain foundations, not the timeline UI implementation.

## C1. Timebase

- [ ] Implement rational frame-rate arithmetic.
- [ ] Implement frame index to composition time conversion.
- [ ] Implement composition time to nearest frame conversion.
- [ ] Implement source time and layer-local time mapping.
- [ ] Implement reverse playback and time stretch mapping.
- [ ] Implement frame-accurate trim boundary calculations.
- [ ] Implement time-range intersection and clamping.
- [ ] Implement drop-frame and non-drop-frame timecode formatting where applicable.
- [ ] Add property-based tests for conversion round trips and boundary conditions.

## C2. Timeline domain services

- [ ] Define track/layer ordering independent of UI row indices.
- [ ] Define clip interval and overlap queries.
- [ ] Define visible-time-range queries.
- [ ] Define snapping candidates and snap priority.
- [ ] Define source-bounded trim rules.
- [ ] Define split-at-time semantics.
- [ ] Define ripple and non-ripple edit semantics.
- [ ] Define magnetic snapping and frame alignment.
- [ ] Define selection ranges and multi-layer operations.
- [ ] Define viewport state as transient UI state, not serialized composition data unless explicitly saved as workspace preference.
- [ ] Add large-project tests with hundreds of layers and long compositions.

## C3. Coordinate contract

- [ ] Define one authoritative time-to-content-coordinate transform.
- [ ] Define its inverse and precision guarantees.
- [ ] Define viewport origin, horizontal offset, zoom, and visible time range.
- [ ] Define anchored zoom around the pinch focal point.
- [ ] Define snapping and hit-testing in the same coordinate space.
- [ ] Ensure ruler, clips, keyframes, playhead, markers, cache ranges, and graph editor use the same mapping.
- [ ] Keep playhead scrubbing separate from viewport panning.
- [ ] Keep ruler scrubbing separate from horizontal scrolling.
- [ ] Add invariant tests that all timeline elements map the same timestamp to the same x coordinate.

# D. Media ingestion and asset pipeline

## D1. Import and inspection

- [ ] Import video, audio, still images, image sequences, and supported document assets.
- [ ] Use security-scoped access and copy/import policies correctly.
- [ ] Inspect container, codec, dimensions, frame rate, duration, rotation, color metadata, and audio streams.
- [ ] Inspect variable-frame-rate media and preserve source presentation timestamps.
- [ ] Detect unsupported or damaged media with actionable errors.
- [ ] Handle files with no audio, no video, multiple streams, or unusual metadata.
- [ ] Handle iCloud placeholders and files that are not yet downloaded.
- [ ] Generate stable media IDs and deduplicate by content fingerprint where safe.
- [ ] Preserve original filenames and source URLs as metadata.
- [ ] Add import cancellation and progress reporting.

## D2. Decode pipeline

- [ ] Implement VideoToolbox asset reader/decode session management.
- [ ] Support common H.264 and HEVC profiles available on target devices.
- [ ] Handle ProRes and image formats where supported by the platform.
- [ ] Preserve presentation timestamps and decode ordering.
- [ ] Handle B-frames, keyframe seeking, and decoder preroll.
- [ ] Implement accurate random-access seeking.
- [ ] Handle variable-frame-rate sources.
- [ ] Handle orientation, clean aperture, pixel aspect ratio, and color metadata.
- [ ] Handle decoder reconfiguration after format changes.
- [ ] Implement FFmpeg fallback only for formats VideoToolbox cannot decode.
- [ ] Ensure decoder fallback does not change source time semantics.
- [ ] Add tests using a curated media fixture corpus.

## D3. Asset derivatives

- [ ] Generate thumbnails without blocking the main thread.
- [ ] Generate timeline strip thumbnails with bounded concurrency.
- [ ] Generate audio waveform peak pyramids.
- [ ] Generate proxy media for expensive sources.
- [ ] Store derivative metadata and source fingerprints.
- [ ] Invalidate derivatives when source media changes.
- [ ] Add cache eviction and regeneration policies.
- [ ] Avoid retaining full-resolution source frames for thumbnail work.
- [ ] Add progress, cancellation, and failure recovery.

## D4. Media relinking

- [ ] Detect missing media when opening a project.
- [ ] Relink one asset or multiple assets.
- [ ] Match relink candidates using fingerprints and metadata.
- [ ] Preserve layer references after relinking.
- [ ] Warn when a replacement differs in duration, frame rate, dimensions, or audio layout.
- [ ] Add tests for moved, renamed, duplicated, and unavailable media.

# E. Preview and composition rendering

## E1. Render graph

- [ ] Define a render graph for layers, effects, masks, transforms, blending, and nested compositions.
- [ ] Define graph node inputs, outputs, dependencies, and invalidation rules.
- [ ] Detect cycles and invalid graph connections.
- [ ] Separate render planning from GPU execution.
- [ ] Compile render plans by composition revision.
- [ ] Reuse unchanged render subgraphs.
- [ ] Define deterministic z-order and compositing semantics.
- [ ] Define alpha premultiplication rules.
- [ ] Define color conversion and working color space.
- [ ] Add render graph unit tests.

## E2. Metal renderer

- [ ] Establish Metal device and command queue lifecycle.
- [ ] Build shader library and pipeline state cache.
- [ ] Implement texture formats and color-space handling.
- [ ] Implement source texture sampling and orientation correction.
- [ ] Implement layer transform matrices.
- [ ] Implement opacity and blend modes.
- [ ] Implement masks and clipping.
- [ ] Implement offscreen render targets.
- [ ] Implement render target pooling and reuse.
- [ ] Implement nested composition surfaces.
- [ ] Implement effect pass scheduling.
- [ ] Handle device loss and allocation failure.
- [ ] Add GPU validation and shader tests.

## E3. Swift/Metal frame handoff

- [ ] Implement VideoToolbox output to CVPixelBuffer.
- [ ] Map CVPixelBuffer to Metal textures using CVMetalTextureCache.
- [ ] Document pixel-buffer and texture lease lifetimes.
- [ ] Avoid unnecessary CPU pixel copies.
- [ ] Present preview through MTKView or an equivalent Metal-backed surface.
- [ ] Keep render work off the main thread.
- [ ] Drop stale preview frames rather than queueing unlimited work.
- [ ] Add frame sequence IDs so older asynchronous results cannot overwrite newer seeks.
- [ ] Add resize, orientation, and drawable-size handling.
- [ ] Add integration tests for seek-to-preview correctness.

## E4. Playback scheduler

- [ ] Implement play, pause, stop, seek, and frame-step operations.
- [ ] Drive playback from a monotonic clock and composition timebase.
- [ ] Synchronize video presentation with audio output.
- [ ] Schedule decode ahead within a bounded window.
- [ ] Apply back-pressure when decode or render falls behind.
- [ ] Cancel obsolete seeks and renders.
- [ ] Define dropped-frame behavior and playback status.
- [ ] Implement playback loop and work-area playback.
- [ ] Implement reverse and variable-speed playback where supported.
- [ ] Implement playback-follow state for the future timeline viewport.
- [ ] Add drift, frame pacing, and long-playback tests.

# F. Animation and transform engine

## F1. Property system

- [ ] Define typed animatable properties.
- [ ] Support scalar, vector, color, boolean/discrete, angle, and path values.
- [ ] Define static values and animated values through one evaluation interface.
- [ ] Define property IDs and stable serialization keys.
- [ ] Define property constraints and units.
- [ ] Define property dependency and invalidation tracking.
- [ ] Add deterministic evaluation tests.

## F2. Keyframes and interpolation

- [ ] Define keyframe IDs, timestamps, values, interpolation type, and tangent data.
- [ ] Implement hold, linear, and cubic Bézier interpolation.
- [ ] Implement temporal easing with speed and influence controls.
- [ ] Implement spatial Bézier paths and tangent handles.
- [ ] Support roving spatial keyframes where applicable.
- [ ] Preserve temporal curves when keyframes move.
- [ ] Preserve spatial tangents when keyframes move.
- [ ] Implement keyframe insertion, deletion, copy, paste, and duplication.
- [ ] Implement multi-keyframe selection and time shifting.
- [ ] Implement frame snapping.
- [ ] Compile/cache evaluators by composition revision, layer ID, and property ID.
- [ ] Invalidate only affected evaluators after edits.
- [ ] Add numerical tests for endpoints, overshoot, discontinuities, and extreme values.

## F3. Transform system

- [ ] Implement anchor point, position, scale, rotation, and opacity.
- [ ] Implement 2D transform matrix composition and inverse transforms.
- [ ] Implement parent-space and composition-space conversion.
- [ ] Implement uniform and non-uniform scaling.
- [ ] Implement rotation normalization and multi-turn values.
- [ ] Implement position trackpad coordinate mapping.
- [ ] Implement direct manipulation and numeric property editing through the same property model.
- [ ] Implement motion path evaluation and tangent editing.
- [ ] Implement transform bounds and hit testing.
- [ ] Add tests for nested transforms, negative scale, and anchor changes.

## F4. Graph editor engine

- [ ] Define graph data independent of graph UI.
- [ ] Support value graph and speed graph evaluation.
- [ ] Define graph domains, ranges, and normalization.
- [ ] Implement Bézier handle constraints and tangent continuity.
- [ ] Implement graph sampling and adaptive curve tessellation.
- [ ] Support selected keyframe subsets.
- [ ] Keep graph time range synchronized with timeline time range.
- [ ] Add graph numerical and serialization tests.

# G. Audio engine

## G1. Audio media and timing

- [ ] Inspect audio stream format, sample rate, channels, duration, and timestamps.
- [ ] Define sample-time to composition-time conversion.
- [ ] Support audio-only clips and audio extracted from video.
- [ ] Support multiple audio tracks without a fixed product-level track limit.
- [ ] Implement source in/out points and clip offset.
- [ ] Implement mute, solo, gain, pan, and channel mapping.
- [ ] Implement reverse/variable-rate audio policy and document unsupported cases.

## G2. Playback and mixing

- [ ] Build AVAudioEngine graph lifecycle.
- [ ] Schedule audio against composition clock.
- [ ] Implement track gain and clip gain.
- [ ] Implement volume keyframes and automation.
- [ ] Implement fades and crossfades.
- [ ] Implement pan and stereo balance.
- [ ] Implement audio mixing across nested compositions.
- [ ] Keep real-time callbacks allocation-free and non-blocking.
- [ ] Handle route changes, interruptions, Bluetooth, and sample-rate changes.
- [ ] Add sync and glitch tests.

## G3. Waveforms and audio tools

- [ ] Generate waveform peak pyramids.
- [ ] Render waveform data at timeline zoom levels.
- [ ] Implement waveform cache invalidation.
- [ ] Implement audio trim, split, slip, and fade operations.
- [ ] Implement audio clip speed changes where supported.
- [ ] Add audio scrubbing and playback preview.
- [ ] Add waveform accuracy and performance tests.

# H. Effects, compositing, and visual tools

## H1. Effect framework

- [ ] Define versioned effect descriptors and parameter schemas.
- [ ] Define stable effect IDs and namespaced built-in IDs.
- [ ] Define effect input/output formats and color-space requirements.
- [ ] Define parameter types, ranges, defaults, and keyframe support.
- [ ] Define effect serialization and migration.
- [ ] Define effect ordering and multi-pass behavior.
- [ ] Cache compiled pipelines and effect instances.
- [ ] Load effect metadata once and avoid rescanning on every panel open.
- [ ] Validate imported effect packages and reject reserved built-in namespaces.
- [ ] Define failure isolation when an effect fails to compile or render.
- [ ] Add effect ABI and render tests.

## H2. Core effects

- [ ] Implement color correction and grading primitives.
- [ ] Implement brightness, contrast, saturation, exposure, temperature, and tint.
- [ ] Implement blur and sharpen.
- [ ] Implement shadow, glow, and basic lighting.
- [ ] Implement chroma key.
- [ ] Implement distortion and transform effects.
- [ ] Implement LUT import and application.
- [ ] Implement masks and feathering.
- [ ] Implement blend modes and track mattes.
- [ ] Implement motion blur.
- [ ] Implement effect parameter animation.
- [ ] Profile multi-pass effects on low-memory devices.

## H3. Transitions

- [ ] Define transition model and timing.
- [ ] Implement cross dissolve and fade.
- [ ] Implement wipes and directional transitions.
- [ ] Implement transition easing.
- [ ] Support transitions between adjacent clips/layers.
- [ ] Define transition behavior at trim boundaries.
- [ ] Add transition preview/export parity tests.

# I. Text, vector, and shape engine

## I1. Text

- [ ] Define editable text document model.
- [ ] Support font family, weight, size, alignment, line spacing, tracking, and color.
- [ ] Support text box dimensions, wrapping, and overflow.
- [ ] Support text outlines, fills, and shadows.
- [ ] Handle font availability and project font dependencies.
- [ ] Implement text rasterization or vector rendering through a stable render interface.
- [ ] Implement per-layer text animation.
- [ ] Define glyph/layout caching and invalidation.
- [ ] Add text serialization and rendering tests.

## I2. Shapes and vectors

- [ ] Define path, vertex, tangent, fill, stroke, and gradient models.
- [ ] Support rectangle, ellipse, polygon, star, and custom paths.
- [ ] Support fill rules, stroke caps, joins, and dashes.
- [ ] Support gradients and opacity.
- [ ] Support vector transforms and path animation.
- [ ] Support grouping and nested vector groups.
- [ ] Add path editing and rendering tests.

## I3. Advanced layer types

- [ ] Implement null layers for parenting and control.
- [ ] Implement adjustment layers.
- [ ] Implement precomposition layers.
- [ ] Implement masks, clipping, and track mattes.
- [ ] Implement layer parenting and transform inheritance.
- [ ] Implement blend modes.
- [ ] Define and test nested composition recursion limits and cycle protection.

# J. Project storage, recovery, and portability

## J1. Native project package

- [ ] Replace metadata-only project persistence with complete composition serialization.
- [ ] Define .lumapjf package structure and manifest.
- [ ] Store project document, media references, generated derivatives, and dependency metadata.
- [ ] Define media embedding versus external-link policy.
- [ ] Support metadata-only import only as an explicit documented mode, not as full project portability.
- [ ] Write projects atomically using temporary files and replace.
- [ ] Add checksums and package integrity validation.
- [ ] Handle interrupted writes and low-storage failures.
- [ ] Add package size estimation and storage accounting.
- [ ] Add round-trip tests with video, audio, text, shapes, effects, and nested compositions.

## J2. Autosave and recovery

- [ ] Implement debounced autosave after committed transactions.
- [ ] Persist recovery checkpoints.
- [ ] Recover after crash or forced termination.
- [ ] Detect incomplete writes and recover the last valid checkpoint.
- [ ] Avoid saving transient gestures as dozens of separate transactions.
- [ ] Add explicit save status and unsaved-change state.
- [ ] Add crash-recovery integration tests.

## J3. Cloud-ready architecture

- [ ] Separate project identity from local file path.
- [ ] Define content hashes for media and project assets.
- [ ] Define syncable package manifests and version metadata.
- [ ] Define conflict detection and merge policy before enabling sync.
- [ ] Keep local editing functional without a network connection.
- [ ] Do not introduce cloud dependency into the first editor runtime.

# K. History, selection, and interaction services

- [ ] Implement undo/redo as transaction history over domain commands.
- [ ] Group continuous gestures into one undoable transaction.
- [ ] Support undo/redo for multi-layer operations.
- [ ] Define history memory limits and checkpoint compaction.
- [ ] Implement persistent selection IDs and transient selection state.
- [ ] Implement multi-select and range selection.
- [ ] Implement layer focus and active property target.
- [ ] Implement gesture ownership arbitration between preview, timeline, graph, and panels.
- [ ] Define touch cancellation and interrupted-gesture behavior.
- [ ] Add accessibility actions for essential editing operations.
- [ ] Add tests for command replay, rollback, and history consistency.

# L. Export and render output

## L1. Export planning

- [ ] Define export settings: resolution, frame rate, codec, bitrate/quality, color space, and audio format.
- [ ] Validate export settings against device capabilities.
- [ ] Build a deterministic export render plan from the composition.
- [ ] Ensure export uses the same composition semantics as preview.
- [ ] Define missing-media and unsupported-effect export behavior.
- [ ] Define export destination and temporary-file policy.

## L2. Encoding and muxing

- [ ] Implement VideoToolbox H.264 encoding.
- [ ] Implement HEVC encoding where supported.
- [ ] Implement audio encoding and muxing.
- [ ] Preserve frame timestamps and audio/video synchronization.
- [ ] Implement variable frame rate policy and output frame pacing.
- [ ] Implement color metadata and orientation metadata.
- [ ] Implement export progress, cancellation, and cleanup.
- [ ] Handle disk-full, thermal pressure, and encoder failures.
- [ ] Verify output files with independent media inspection.
- [ ] Add export correctness tests for frame count, duration, dimensions, audio sync, and color.

## L3. Export lifecycle

- [ ] Prevent duplicate concurrent exports when unsupported.
- [ ] Support background task behavior within iOS limits.
- [ ] Persist export job state sufficiently to report interrupted exports.
- [ ] Implement retry policy for recoverable failures.
- [ ] Keep the source project unchanged by export.
- [ ] Add end-to-end export fixtures and regression tests.

# M. Performance, stability, and device adaptation

## M1. Memory and caching

- [ ] Define memory budgets by device capability tier.
- [ ] Bound decoded-frame, texture, thumbnail, waveform, and render-target caches.
- [ ] Implement LRU or cost-based eviction.
- [ ] Respond to memory warnings by dropping caches and lowering preview quality.
- [ ] Avoid unbounded queues and per-frame allocations.
- [ ] Avoid retaining full-resolution frames longer than required.
- [ ] Add memory stress tests with long compositions and many layers.

## M2. Performance

- [ ] Establish frame-time budgets for interactive preview.
- [ ] Profile decode, render, composition evaluation, audio, and UI independently.
- [ ] Cache keyframe evaluators and render plans by revision.
- [ ] Avoid repeated sorting, filtering, and allocation in per-frame paths.
- [ ] Use bounded background concurrency.
- [ ] Apply thermal-state-aware quality adaptation.
- [ ] Benchmark older supported iPhones and current iPhones/iPads.
- [ ] Ensure preview degradation never changes export output.
- [ ] Add automated performance regression thresholds.

## M3. Stability

- [ ] Handle app background/foreground transitions.
- [ ] Handle memory pressure and thermal pressure.
- [ ] Handle media permission changes and file-provider errors.
- [ ] Handle renderer/device initialization failure.
- [ ] Handle malformed project files and corrupt media.
- [ ] Add crash diagnostics with project and engine revision identifiers.
- [ ] Add fuzz tests for project parsing and command validation.
- [ ] Run long-duration playback, editing, and export soak tests.

# N. Verification and acceptance gates

## N1. Required automated tests

- [ ] C++ unit tests for time math, composition evaluation, commands, animation, and render planning.
- [ ] Swift tests for project storage, import coordination, lifecycle, and UI state adapters.
- [ ] ABI tests for every public function and error path.
- [ ] Media fixture tests for supported codecs and malformed inputs.
- [ ] Golden-frame render tests.
- [ ] Audio synchronization and waveform tests.
- [ ] Project migration and recovery tests.
- [ ] Undo/redo transaction tests.
- [ ] Performance and memory regression tests.
- [ ] CI simulator and device builds on every relevant change.

## N2. Manual device validation

- [ ] Validate on the iPhone 8 baseline where practical.
- [ ] Validate on iPhone 11 as the primary test device.
- [ ] Validate on a current iPhone.
- [ ] Validate on iPad in portrait and landscape.
- [ ] Test low-storage and low-memory conditions.
- [ ] Test long 1080p compositions with multiple layers.
- [ ] Test mixed frame rates and variable-frame-rate footage.
- [ ] Test background/foreground during playback and export.
- [ ] Compare preview and exported frames.

## N3. Foundation exit criteria

The main editor can be built against real services only when all of the following are true:

- [ ] A project can be created, saved, reopened, migrated, and recovered.
- [ ] A composition can be evaluated at any valid timestamp deterministically.
- [ ] Video and audio assets can be imported, inspected, decoded, cached, and relinked.
- [ ] The preview renderer can display a decoded frame and composite multiple layers.
- [ ] Playback, pause, frame-step, and seek work with bounded latency and cancellation.
- [ ] Layer create, delete, duplicate, reorder, trim, and split commands work without timeline UI.
- [ ] Transform properties and keyframe evaluation work independently of UI controls.
- [ ] Undo/redo reliably restores document state.
- [ ] Audio playback and video synchronization work.
- [ ] A basic composition can be exported with correct duration, dimensions, frame rate, and audio sync.
- [ ] CI covers the core engine and app integration.
- [ ] No core engine path required by the editor is still a placeholder or returns UNSUPPORTED.

---

# O. Main editor implementation after foundation

This is the next milestone after the foundation gates. It is included here so the foundation APIs are designed for the real editor rather than a throwaway prototype.

## O1. Editor workspace

- [ ] Implement the reference-matched editor shell and responsive iPhone/iPad layout.
- [ ] Implement composition preview with fit/fill/zoom and fullscreen mode.
- [ ] Implement transport controls connected to playback services.
- [ ] Implement project settings and composition settings.
- [ ] Implement media/asset browser and import sheet.
- [ ] Implement layer inspector and contextual actions.
- [ ] Implement transform panel with trackpad and numeric controls.
- [ ] Implement effects and keyframe property panels.
- [ ] Implement compact panels that do not unexpectedly resize or displace the preview.

## O2. Timeline UI

- [ ] Implement timeline viewport state and one shared coordinate transform.
- [ ] Implement time ruler, playhead, timecode, and markers.
- [ ] Implement pan, pinch zoom, horizontal and vertical scrolling.
- [ ] Implement playback-follow and fit composition/selection.
- [ ] Implement track headers, hierarchy, root ordering, and audio track organization.
- [ ] Implement unlimited logical tracks with virtualization for visible rows.
- [ ] Implement clip blocks for video, image, audio, text, shape, and precomposition layers.
- [ ] Implement clip selection, multi-selection, drag, reorder, trim, slip, and split.
- [ ] Implement snapping, guides, and source-bounded trimming.
- [ ] Implement track lock, visibility, solo, mute, and collapse.
- [ ] Implement thumbnail strips and waveform lanes.
- [ ] Implement keyframe lanes and direct keyframe selection/dragging.
- [ ] Implement graph editor with value and speed graphs.
- [ ] Synchronize graph editor and timeline visible time ranges.
- [ ] Implement markers, work area, loop range, and cache/progress indicators.
- [ ] Implement gesture arbitration so scrubbing, panning, pinch zoom, clip drag, and keyframe drag never conflict.
- [ ] Add timeline accessibility and performance tests for large projects.

## O3. Editing workflow and finishing tools

- [ ] Implement split, trim, duplicate, delete, reorder, group, and precompose workflows.
- [ ] Implement masks, track mattes, blend modes, and adjustment layers.
- [ ] Implement text and shape editing tools.
- [ ] Implement effect browsing, parameter editing, presets, and keyframe animation.
- [ ] Implement transitions and motion blur controls.
- [ ] Implement audio fades, volume automation, and waveform editing.
- [ ] Implement project import/export and media relinking workflows.
- [ ] Implement export settings, queue, progress, and completion UI.
- [ ] Implement onboarding and contextual help for advanced editing tools.

## O4. Editor release acceptance

- [ ] Complete a real editing workflow from project creation through media import, multi-layer editing, animation, audio, preview, save/reopen, and export.
- [ ] Validate the workflow on older and current supported iPhones and iPads.
- [ ] Compare editor layout against supplied references.
- [ ] Fix all critical and high-severity crashes, data-loss bugs, and export correctness issues.
- [ ] Complete accessibility, localization, and performance audits.
- [ ] Produce a signed internal distribution build when signing assets are configured.

---

# Recommended implementation sequence

1. A: architecture, build, ABI, and ownership.
2. B: project, composition, layer, and command domain.
3. C: timebase and timeline domain primitives.
4. D: media import, inspection, decode, and derivatives.
5. E: preview renderer and playback scheduler.
6. F: transform, keyframe, interpolation, and graph evaluation.
7. G: audio engine and waveform pipeline.
8. H: effect framework and core compositing.
9. I: text, vector, and advanced layer types.
10. J and K: persistence, recovery, transactions, history, and interaction services.
11. L and M: export, performance, stability, and device adaptation.
12. N: foundation exit verification.
13. O: build the complete editor UI and connect it to the production services.

## Scope discipline

Do not attempt to implement every advanced effect before proving the core vertical slice. The non-negotiable foundation is project data, media import/decode, composition evaluation, Metal preview, playback/seek, edit commands, transforms/keyframes, audio, persistence/history, and a basic correct export. Advanced effects, transitions, vector authoring, and specialized tools can be delivered in staged increments after the core contracts are stable. This sequencing avoids building a large UI on top of fake or unstable engine APIs.
