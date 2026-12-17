# Luma Roadmap

Luma is being built as a real native mobile video and motion-graphics editor. The full engineering checklist and acceptance criteria live in [EDITOR_FOUNDATION_TASKS.md](EDITOR_FOUNDATION_TASKS.md).

## Current state
- [x] Native SwiftUI iOS/iPadOS app foundation, iOS 16 minimum.
- [x] C++20 engine skeleton and versioned C ABI.
- [ ] Production editing engine. The C ABI open, seek, render, and export entry points still return `LUMA_ENGINE_UNSUPPORTED`.
- [ ] Connect the engine package store to the project library; complete media import, playback, rendering, audio, and export.
- [ ] Production editor workspace and timeline. The current `EditorWorkspaceView` remains a UI scaffold with local-only state and placeholder preview/export controls.

## Milestone 1: Engine contracts and project domain
- [ ] Finalize engine ownership, threading, error, cancellation, and C ABI contracts.
- [ ] Implement project, composition, layer, media-reference, and command domain models.
- [ ] Implement rational timebase and deterministic composition evaluation.
- [ ] Implement transaction and change-notification interfaces.
- [ ] Add C++ and Swift contract tests.

## Milestone 2: Media and preview vertical slice
- [ ] Import and inspect real video, image, and audio assets.
- [ ] Decode video using VideoToolbox with a controlled compatibility fallback.
- [ ] Map decoded CVPixelBuffers to Metal textures without unnecessary CPU copies.
- [ ] Composite a source layer and present it through a Metal-backed preview.
- [ ] Implement accurate seek, frame-step, play, pause, cancellation, and bounded scheduling.
- [ ] Validate on older supported iPhones and iPhone 11.

## Milestone 3: Editing and animation engine
- [ ] Implement layer editing commands, trim/split/reorder, and undo/redo.
- [ ] Implement transform properties and coordinate conversion.
- [ ] Implement keyframe interpolation, temporal Bézier, spatial paths, and evaluator caching.
- [ ] Implement value/speed graph evaluation.
- [ ] Implement nested composition, parenting, masks, and blend-mode semantics.

## Milestone 4: Audio, effects, and authoring
- [ ] Implement AVAudioEngine playback, mixing, synchronization, fades, and automation.
- [ ] Implement waveform generation and cache.
- [ ] Implement effect descriptors, parameter evaluation, and Metal effect passes.
- [ ] Implement text and vector shape models and rendering.
- [ ] Implement transitions, adjustment layers, and precompositions.

## Milestone 5: Persistence and export
- [ ] Implement complete versioned .lumapjf project packages.
- [ ] Implement atomic save, autosave, crash recovery, migration, and media relinking.
- [ ] Implement VideoToolbox export and audio muxing.
- [ ] Verify preview/export semantic parity and output correctness.

## Milestone 6: Performance and foundation exit
- [ ] Bound all caches and background queues.
- [ ] Profile decode, composition evaluation, Metal rendering, audio, and export.
- [ ] Add memory/thermal adaptation without changing project semantics.
- [ ] Complete automated tests, device tests, and long-session stability tests.
- [ ] Pass every foundation exit criterion in EDITOR_FOUNDATION_TASKS.md.

## Milestone 7: Main editor UI
- [ ] Build the reference-matched editor shell and responsive preview/inspector panels.
- [ ] Build the timeline viewport, ruler, playhead, track hierarchy, and clip editing.
- [ ] Build direct keyframe editing and Graph Editor UI.
- [ ] Build audio waveform and audio editing UI.
- [ ] Connect effects, text, shape, mask, transition, and precomposition tools.
- [ ] Complete end-to-end editing, save/reopen, and export workflows.
- [ ] Complete accessibility, localization, performance, and visual reference QA.

## Delivery rule
Do not promote a milestone to complete because a screen or API exists. Require working behavior, automated coverage, and successful CI/device verification. The main editor UI must consume real project and engine services; do not use placeholder-only editing state as a substitute.
