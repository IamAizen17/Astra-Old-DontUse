# Luma Roadmap

## Milestone 1: Editor UI foundation
- [x] Establish Luma identity and documentation.
- [x] Create shared React Native editor shell.
- [x] Add preview, transport, timeline and playhead regions.
- [x] Add UI-only layer insertion for video, audio, text and shape.
- [ ] Validate on a physical 4 GB Android device.
- [ ] Validate iPhone and browser layouts.
- [ ] Review and accept editor UI before Home work.

## Milestone 2: Editor UI completion
- [ ] Contextual property inspector.
- [ ] Media and asset picker.
- [ ] Timeline viewport gestures and ruler scrubbing.
- [ ] Track hierarchy, visibility, mute, solo and lock.
- [ ] Web keyboard and pointer interactions.
- [ ] Tablet and desktop layouts.

## Milestone 3: Home and project management
- [ ] Home dashboard.
- [ ] Projects library.
- [ ] New project/composition setup.
- [ ] Assets library.
- [ ] Settings.

## Milestone 4: Shared document and command model
- [ ] Versioned project schema.
- [ ] Composition, layer and media-reference models.
- [ ] Command transactions and undo/redo.
- [ ] Autosave and recovery.

## Milestone 5: C++20 editing engine
- [ ] C++ core and stable C ABI.
- [ ] Timeline evaluation and frame scheduling.
- [ ] Hardware decoder integration.
- [ ] Renderer abstraction and GPU backends.
- [ ] Effects graph and keyframe evaluation.
- [ ] Audio graph and export pipeline.

## Milestone 6: Platform integration
- [ ] iOS Swift adapter and Metal backend.
- [ ] Android JNI adapter and Vulkan backend.
- [ ] WebAssembly adapter and WebGPU/WebGL backend.
- [ ] Memory-pressure and thermal adaptation.
- [ ] Device-tier benchmarks and regression suite.

## Release gates
A milestone requires type checks, platform builds, interaction tests and appropriate device validation.