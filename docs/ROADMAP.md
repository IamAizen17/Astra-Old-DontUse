# Luma Roadmap

## Milestone 1: Mobile editor workspace UI
- [x] Establish Luma product identity and mobile-only direction.
- [x] Remove browser and web application dependencies and plans.
- [x] Build the shared React Native editor workspace for Android and iOS.
- [x] Implement the reference-based preview, transport, timecode, playhead and add-layer sheet.
- [ ] Validate on a physical 4 GB Android device.
- [ ] Validate on iPhone and iPad.
- [ ] Review and accept the editor workspace before Home work.

## Milestone 2: Complete editor interaction design
- [ ] Layer selection and contextual property inspector.
- [ ] Native media picker integration.
- [ ] Timeline viewport gestures and ruler scrubbing.
- [ ] Track hierarchy, visibility, mute, solo and lock controls.
- [ ] Transform controls and property panels.
- [ ] Tablet layout refinement and accessibility review.

## Milestone 3: Native engine foundation
- [ ] Define the versioned C ABI and error model.
- [ ] Define project, composition, layer and media-reference schemas.
- [ ] Establish command transactions and undo/redo.
- [ ] Establish timeline timebase and frame scheduler.
- [ ] Create C++20 core build for iOS and Android.
- [ ] Add Swift and Kotlin/JNI adapters.
- [ ] Add unit tests and cross-platform parity tests.

## Milestone 4: Media and rendering
- [ ] Hardware video decoding on iOS and Android.
- [ ] Metal rendering backend.
- [ ] Vulkan rendering backend with Android fallback strategy.
- [ ] Shared composition and effects graph.
- [ ] Keyframe evaluation and timeline playback.
- [ ] Audio decode, mixing and processing.
- [ ] Native export pipeline.

## Milestone 5: Project workflow
- [ ] Project persistence and recovery.
- [ ] Home dashboard.
- [ ] Projects library.
- [ ] Assets library.
- [ ] Application settings.

## Performance and release gates

The initial performance reference is an Android device with 4 GB RAM. Use adaptive preview resolution, bounded frame caches, limited worker concurrency and memory-pressure handling. Benchmark on physical Android and Apple devices. A milestone is not complete based on UI appearance alone; require tests and device validation appropriate to the changed area.