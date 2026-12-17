# Engine Architecture

## Runtime ownership

- SwiftUI owns presentation and transient user-facing state.
- Swift owns the persisted project/composition/layer value models, validation, package I/O, autosave scheduling, AVAudioEngine, VideoToolbox sessions, CVMetalTextureCache, Metal view integration, permissions and platform lifecycle.
- The current deterministic timeline primitives and editing command transaction layer are implemented in Swift so the application and XCTest targets can use value-semantic APIs directly.
- C++20 is the native engine boundary for performance-critical composition evaluation, render planning, scheduling and future high-volume timeline operations. C++ implementation details never cross the C ABI.
- Metal executes GPU rendering.
- VideoToolbox is the primary decode and encode path. FFmpeg remains a narrowly scoped compatibility fallback for unsupported media.

## Project and composition domain

`ProjectDomain.swift` defines the stable UUID-backed `LumaProjectModel`, composition, layer, asset, track, property and keyframe records. The existing `LumaProjectDocument` remains the separate SwiftUI metadata backup/export wrapper. Frame rates are rational values. Imported documents are validated for schema version, resolution, duration, stable IDs, asset references, layer timing, track membership, and precomposition cycles.

`TimelineEngine.swift` provides rational frame/time conversion, frame ranges, track relationships, viewport coordinate transforms, anchored zoom, panning, source-bounded trimming and split calculations. Timeline viewport state is transient and is not serialized into the composition.

`EditingCommandEngine.swift` applies typed layer mutations against a candidate document. Each transaction validates before commit, so a failed command leaves the prior document untouched. Undo and redo restore immutable document snapshots. The commit callback is the integration point for debounced autosave.

## Native project package

`.lumapjf` is a directory package containing `manifest.json`, `project.json`, and an `Assets/` directory. The package store copies supplied media into package-relative paths, validates paths and references, writes into a temporary sibling package, then replaces the destination with rollback protection. Autosave checkpoints are stored separately under Application Support and can be enumerated for recovery.

The current schema version is 1. The decoder includes a version gate and a version-0 normalization hook; additional released-schema migrations require explicit fixtures and tests. External media relinking, checksum verification, and package-level incremental writes remain future work.

## Versioned C ABI and ownership

The ABI is declared in `LumaEngine.h`. It uses opaque engine handles, fixed-width scalar types, explicit status codes, texture handles and frame metadata. The implemented `luma_engine_frame_to_time` function performs checked rational conversion and is exercised from Swift tests.

Engine handles are created and destroyed by the C++ implementation. No C++ object, STL type, exception, or borrowed Swift object crosses the ABI. Pointer outputs are caller-owned and must remain valid for the duration of the call.

Media open, seek, render and export still return `LUMA_ENGINE_UNSUPPORTED`; `luma_engine_cancel` is currently a no-op and the engine handle is an empty lifecycle shell. The domain foundation does not claim that media decoding or rendering is implemented.

## Frame handoff and media pipeline

The target path is VideoToolbox decode to CVPixelBuffer, then CVMetalTextureCache mapping to a Metal texture. The C ABI receives a stable texture handle plus dimensions, pixel format and presentation timestamp. Do not copy pixel data through CPU memory and do not pass CVPixelBuffer ownership into C++.

Texture lifetime remains owned by the Swift adapter. The engine must not retain a texture beyond the documented frame lease.

## Audio

Swift owns AVAudioEngine nodes and device integration. C++ will own timeline audio scheduling and mix-plan evaluation when that engine phase is implemented. Real-time callbacks must remain allocation-free and non-blocking.

## Scheduling and cancellation

Future decode and render work runs away from the main thread at utility/background QoS. Each seek/render request carries a cancellation token. New scrub requests cancel stale work; bounded queues apply back-pressure rather than accumulating obsolete frames.

## Memory policy

- Preview resolution is device-tiered; half-resolution or 720p-capped preview is the initial low-memory budget.
- Export uses composition output resolution.
- Preallocate reusable texture/frame pools.
- Keep decoded frame retention bounded and avoid multiple full-resolution decoded frames on low-memory devices.
- Generate timeline thumbnails at thumbnail resolution.
- Respond to memory warnings by dropping caches and reducing preview quality.


## App integration status

The current Home/Projects UI uses the lightweight `LumaProject` metadata model stored in `UserDefaults`. It is not yet mapped to `LumaProjectModel` or `LumaProjectPackageStore`. The `.lumapjf` UI path therefore remains metadata-only, despite the separate engine package-store implementation and its unit tests. The editor workspace is not yet connected to the engine bridge.
