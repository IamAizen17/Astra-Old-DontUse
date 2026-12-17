# Shared UI Architecture

## Current implementation
React Native + TypeScript runs through Expo on iOS and Android and React Native Web in browsers. Shared components must avoid platform-specific media APIs.

## Workspace regions
- Project header: navigation, title, lock, settings and export.
- Composition preview: stable preview surface.
- Transport toolbar: undo/redo placeholders, fit mode, frame stepping and playback.
- Timeline: timecode, ruler, track list, playhead and add action.
- Add sheet: video, audio, text and shape entry points.

Current layer insertion creates UI-only sample rows. It does not create persisted compositions or media-backed layers.

## State boundaries
Temporary UI state currently lives in the editor screen. Move project state and editing commands into typed domain modules as the application grows. Keep transient presentation state separate from document state.

## Planned engine boundary
The C++ engine will expose a narrow, versioned C ABI. iOS uses a Swift wrapper, Android uses JNI/Kotlin, and Web uses WebAssembly/TypeScript. Do not expose C++ implementation types across platform boundaries.

## Rendering boundary
Use a renderer backend interface: Metal, Vulkan and WebGPU/WebGL. Prefer native hardware decoders and encoders where they reduce memory traffic and power use.

## UI requirements
- Compact dark surfaces and restrained mint accent.
- Minimum 44-point interactive targets.
- Stable preview geometry when contextual panels open.
- Timeline viewport owns time-to-pixel mapping.
- Playhead position and timeline scroll offset are independent.
- Adaptive phone, tablet and browser layouts.
- Accessible labels and truthful enabled/disabled states.