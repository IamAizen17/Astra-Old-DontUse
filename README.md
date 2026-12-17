# Luma - Video Editor

Luma is a mobile video and motion-graphics editor for Android and iOS/iPadOS. The product is editor-first, with a shared React Native + TypeScript interface and a C++20 editing/media engine planned behind native platform adapters.

## Current milestone

The editor workspace is the first product surface and follows the supplied portrait reference: project header, composition preview, transport controls, centered timeline playhead, timecode and add-layer sheet. Home and the project library are deferred until the editor foundation is accepted.

The current editor is a UI foundation. It does not yet decode media, render effects, persist projects or export video. Those systems are implemented in later engine milestones.

## Platform and technology

- Android phones and tablets.
- iPhone and iPad.
- Shared UI: React Native + TypeScript.
- Native app tooling: Expo.
- Editing/media engine: C++20 behind a versioned C ABI.
- iOS adapter: Swift; renderer: Metal.
- Android adapter: Kotlin/JNI; renderer: Vulkan with a compatibility fallback.
- Media: native hardware codecs where possible, with FFmpeg components where required.

## Build APK and IPA with GitHub Actions

The `Luma Mobile Builds` workflow builds both native packages through EAS and uploads them as GitHub Actions artifacts.

Required repository secrets:
- `EXPO_TOKEN`
- `EAS_PROJECT_ID`

Complete the one-time Expo/EAS and Apple signing setup in [Build Guide](docs/BUILD.md). After setup, push to `main` or manually run the workflow from the GitHub Actions tab.

## Local development

```sh
npm install
npm run typecheck
npx expo start
```

## Documentation

- [Product foundation](docs/PRODUCT.md)
- [Mobile UI architecture](docs/UI_ARCHITECTURE.md)
- [Editor workspace specification](docs/EDITOR_UI.md)
- [Android and iOS build guide](docs/BUILD.md)
- [Roadmap](docs/ROADMAP.md)

Application name: **Luma - Video Editor**.
