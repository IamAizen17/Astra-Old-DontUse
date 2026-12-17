# Mobile UI Architecture

## Application stack

- React Native + TypeScript for the shared Android and iOS application UI.
- Expo for native development and build tooling.
- Swift for iOS platform integration.
- Kotlin/JNI for Android platform integration.
- C++20 for the shared editing and media engine.

This is a mobile-only application. Do not add React Native Web, browser bundles, WebAssembly targets, web-specific dependencies or web build scripts.

## Editor workspace regions

- Project header: back affordance, project title, lock, settings and export.
- Composition preview: stable black preview surface.
- Transport toolbar: undo/redo placeholders, preview sizing, frame stepping and playback.
- Timeline: timecode, playhead, track rows and add action.
- Add sheet: video, audio, text and shape entry points.

Current layer insertion creates UI-only sample rows. It does not create persisted compositions or media-backed layers.

## State boundaries

Temporary presentation state currently lives in the editor screen. Move project state and editing commands into typed domain modules before engine integration. Keep transient UI state separate from the project document.

## Planned engine boundary

The C++ engine exposes a narrow, versioned C ABI. iOS calls it through a Swift wrapper. Android calls it through a JNI/Kotlin adapter. Do not expose C++ implementation types directly across the platform boundary.

## Rendering boundary

Use a renderer backend interface. The initial native backends are Metal on Apple platforms and Vulkan on Android, with an OpenGL ES fallback for Android devices that cannot support the required Vulkan feature level. Prefer native hardware decoders and encoders where they reduce memory traffic and power use.

## UI requirements

- Compact dark surfaces and restrained mint accent.
- Minimum 44-point interactive targets.
- Stable preview geometry when contextual panels open.
- Timeline viewport owns time-to-pixel mapping.
- Playhead position and timeline scroll offset are independent.
- Responsive phone and tablet layouts.
- Accessible labels and truthful enabled/disabled states.