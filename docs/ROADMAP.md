# Implementation Roadmap

## Phase 0: Native foundation

- [x] Replace the cross-platform project with an iOS-only SwiftUI app.
- [x] Establish the iOS 16 deployment target.
- [x] Add a versioned C ABI and C++20 implementation skeleton.
- [x] Prove Swift-to-C ABI invocation at app startup.
- [ ] Verify the generated Xcode project and simulator build in CI.

## Phase 1: Editor UI

- [x] Build the initial editor workspace against the supplied reference.
- [x] Add transient layer creation and selection.
- [ ] Extract editor state into typed domain models and commands.
- [ ] Implement timeline viewport, ruler mapping, scrubbing and snapping.
- [ ] Implement track hierarchy, selection, reorder and trim interactions.
- [ ] Add keyframe lanes and gesture arbitration.

## Phase 2: Engine boundary and media proof

- [ ] Add ABI contract tests and lifecycle/error tests.
- [ ] Implement project open/close and source metadata.
- [ ] Decode one frame with VideoToolbox and retain FFmpeg as fallback.
- [ ] Map CVPixelBuffer to MTLTexture using CVMetalTextureCache.
- [ ] Present the texture in an MTKView-backed preview.

## Phase 3: Playback and rendering

- [ ] Implement Metal composition rendering.
- [ ] Add cancellation and back-pressure for scrubbing.
- [ ] Add bounded texture pools and device-tier preview resolution.
- [ ] Match preview and export composition semantics.

## Phase 4: Audio and export

- [ ] Integrate AVAudioEngine playback and timeline mixing.
- [ ] Implement VideoToolbox H.264/HEVC export.
- [ ] Add export progress, cancellation and error recovery.
- [ ] Evaluate optional software quality encoding based on benchmarks.

## Phase 5: Low-end optimization

- [ ] Profile A11-class devices and current iPhones/iPads.
- [ ] Enforce memory budgets and memory-warning recovery.
- [ ] Generate thumbnail-sized timeline assets.
- [ ] Benchmark decode, render, audio and export under thermal pressure.
