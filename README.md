# Luma - Video Editor

Luma is an iOS-only video and motion-graphics editor. The app is built with SwiftUI and UIKit where precise interaction is required. The editing engine is C++20 behind a versioned C ABI, with Metal for GPU rendering and Apple's native media frameworks for decoding, encoding and audio.

## Current milestone

The first milestone is the native editor workspace, based on the supplied reference:

- Compact project header with lock, settings and export actions.
- Composition preview.
- Transport controls.
- Timeline ruler, centered playhead, timecode and layer lanes.
- Add-layer sheet.

The current foundation includes validated project/composition/layer models, rational frame-time conversion, timeline editing primitives, transactional layer commands, undo/redo, a separate directory-based .lumapjf package store, autosave/recovery scaffolding, and C++/Swift ABI tests. The Home/Projects metadata store is not yet integrated with the engine package store. The editor UI is a local-state scaffold, not an engine-backed editor. C ABI open, seek, render, and export remain unsupported; media decoding, composition rendering, audio playback, and export are not implemented. Project backups are readable JSON metadata files and are not encrypted or media-complete.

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
- Build: Xcode and XcodeGen. No third-party Swift Package Manager dependencies are currently declared.

## Build

Open `project.yml` with XcodeGen to generate `Luma.xcodeproj`:

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project Luma.xcodeproj -scheme Luma -destination 'generic/platform=iOS Simulator' build
```

GitHub Actions runs XCTest only on every push and pull request. The separate IPA workflow archives and packages the unsigned iOS app on pushes to main and can also be started manually. See [docs/BUILD.md](docs/BUILD.md).

## Documentation

- [Product foundation](docs/PRODUCT.md)
- [Editor UI specification](docs/EDITOR_UI.md)
- [Engine architecture](docs/ENGINE_ARCHITECTURE.md)
- [Build and signing](docs/BUILD.md)
- [Implementation roadmap](docs/ROADMAP.md)
- [Full project audit and prioritized recommendations](docs/PROJECT_AUDIT.md)
