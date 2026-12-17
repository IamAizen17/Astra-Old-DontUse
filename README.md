# Luma - Video Editor

Luma is an iOS-only video and motion-graphics editor. The app is built with SwiftUI and UIKit where precise interaction is required. The editing engine is C++20 behind a versioned C ABI, with Metal for GPU rendering and Apple's native media frameworks for decoding, encoding and audio.

## Current milestone

The first milestone is the native editor workspace, based on the supplied reference:

- Compact project header with lock, settings and export actions.
- Composition preview.
- Transport controls.
- Timeline ruler, centered playhead, timecode and layer lanes.
- Add-layer sheet.

This milestone establishes the UI and proves that Swift can call the C++ engine ABI. Media decoding, rendering, audio, project persistence and export are not implemented yet.

## Platform and minimum OS

- iPhone and iPad.
- Minimum deployment target: iOS 16.
- No Android, web, React Native, Expo, EAS or browser build targets.

## Stack

- UI: SwiftUI.
- Precise timeline gestures: UIKit only where SwiftUI gesture handling is insufficient.
- Engine: C++20 behind a versioned C ABI.
- iOS adapter: Swift.
- Renderer: Metal.
- Decode: VideoToolbox first, FFmpeg only as a final compatibility fallback.
- Encode: VideoToolbox.
- Audio: AVAudioEngine.
- Build: Xcode and XcodeGen; dependencies managed with Swift Package Manager where needed.

## Build

Open `project.yml` with XcodeGen to generate `Luma.xcodeproj`:

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project Luma.xcodeproj -scheme Luma -destination 'generic/platform=iOS Simulator' build
```

GitHub Actions runs the iOS Simulator build on every push and pull request. The workflows produce an unsigned IPA for signing and device testing. The dedicated IPA workflow runs automatically on pushes to main and can also be started manually. See [docs/BUILD.md](docs/BUILD.md).

## Documentation

- [Product foundation](docs/PRODUCT.md)
- [Editor UI specification](docs/EDITOR_UI.md)
- [Engine architecture](docs/ENGINE_ARCHITECTURE.md)
- [Build and signing](docs/BUILD.md)
- [Implementation roadmap](docs/ROADMAP.md)
