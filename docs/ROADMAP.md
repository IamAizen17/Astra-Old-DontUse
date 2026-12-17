# Roadmap

## Phase 0: Native foundation
- [x] iOS-only SwiftUI app, iOS 16 minimum.
- [x] C++20 engine skeleton and versioned C ABI.
- [x] GitHub Actions macOS build and unsigned IPA packaging workflow.
- [ ] Verify Xcode project generation, tests and builds in CI.

## Phase 1: Editor UI
- [x] Initial editor workspace scaffold.
- [x] Separate Home and Editor page directories.
- [ ] Match the user-provided editor reference 1:1.
- [ ] Extract editor state into typed domain models and commands.
- [ ] Implement timeline viewport, ruler mapping, scrubbing and snapping.
- [ ] Implement track hierarchy, selection, reorder and trim interactions.
- [ ] Add keyframe lanes and gesture arbitration.

## Phase 2: Engine and media proof
- [ ] Add ABI contract and lifecycle tests.
- [ ] Implement project open/close and source metadata.
- [ ] Decode a frame with VideoToolbox; FFmpeg remains final fallback.
- [ ] Map CVPixelBuffer to MTLTexture using CVMetalTextureCache.
- [ ] Present through MTKView.

## Phase 3: Playback and rendering
- [ ] Metal composition renderer, cancellation and back-pressure.
- [ ] Bounded texture pools and device-tier preview resolution.
- [ ] Match preview and export composition semantics.

## Phase 4: Audio and export
- [ ] AVAudioEngine playback and timeline mixing.
- [ ] VideoToolbox H.264/HEVC export, progress and cancellation.

## Phase 5: Low-end optimization
- [ ] Profile A11-class devices and newer iPhones/iPads.
- [ ] Memory budgets, warning recovery and thumbnail generation.
- [ ] Benchmark decode, render, audio and export under thermal pressure.
