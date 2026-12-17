# Luma - Video Editor

Luma is a cross-platform video and motion-graphics editor designed around a shared editing experience and a performance-conscious native engine.

## Current milestone

The repository has been reset to a clean Luma foundation. The first implementation milestone is the shared editor workspace UI, based on the supplied portrait editor reference. Home, Projects, Assets and Settings are intentionally deferred until the editor shell is reviewed.

## Technology direction

- Shared interface: React Native + TypeScript
- iOS and Android: Expo native targets
- Web: React Native Web
- Planned editing engine: C++20
- Planned rendering: Metal (Apple), Vulkan (Android), WebGPU/WebGL (browser)
- Planned media integration: native hardware codecs, with FFmpeg where appropriate

The UI is currently a presentation prototype. It does not decode media, render effects, save projects or export video yet.

## Run locally

```sh
npm install
npx expo start
```

Use `npx expo start --android`, `npx expo start --ios` or `npx expo start --web` for a specific target.

## Documentation

- [Product foundation](docs/PRODUCT.md)
- [UI architecture](docs/UI_ARCHITECTURE.md)
- [Editor UI specification](docs/EDITOR_UI.md)
- [Roadmap](docs/ROADMAP.md)

Display name: **Luma - Video Editor**  
Planned repository name: **Luma-Video-Editor**.