# Luma - Video Editor

Luma is a native mobile video and motion-graphics editor for Android and iOS/iPadOS. The product is being built editor-first, with a shared React Native + TypeScript interface and a C++20 media/editing engine planned behind native platform adapters.

## Current milestone

The current deliverable is the editor workspace UI, based on the supplied portrait reference. The first screen contains the project header, composition preview, transport controls, timeline playhead and add-layer sheet. Home, Projects, Assets and Settings screens are intentionally deferred.

The editor screen is currently a UI foundation. It does not yet decode media, render effects, persist projects, or export video. Those systems will be implemented after the editor workspace structure is accepted.

## Platform and technology direction

- Targets: Android and iOS/iPadOS only.
- Shared application UI: React Native + TypeScript.
- Native app tooling: Expo development/build tooling.
- Editing and media engine: C++20, exposed through a stable C ABI.
- iOS integration: Swift adapter and Metal rendering.
- Android integration: Kotlin/JNI adapter and Vulkan, with OpenGL ES fallback where required.
- Media: native hardware codecs where available; FFmpeg components where they provide required format support.

There is no browser or web application target in this project.

## Run locally

```sh
npm install
npx expo start
```

Use `npx expo start --android` or `npx expo start --ios` to launch the app on a device or simulator.

## Documentation

- [Product foundation](docs/PRODUCT.md)
- [Mobile UI architecture](docs/UI_ARCHITECTURE.md)
- [Editor workspace specification](docs/EDITOR_UI.md)
- [Roadmap](docs/ROADMAP.md)

Display name: **Luma - Video Editor**  
Planned repository name: **Luma-Video-Editor**.