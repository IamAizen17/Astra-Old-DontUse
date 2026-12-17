# Engine Architecture

## Runtime ownership

- SwiftUI owns presentation and user-facing state.
- Swift owns AVAudioEngine, VideoToolbox sessions, CVMetalTextureCache, CAMetalLayer/MTKView integration, permissions and lifecycle.
- C++20 owns project evaluation, timeline math, editing commands, compositing plans and render scheduling.
- Metal executes GPU rendering.
- VideoToolbox is the primary decode and encode path.
- FFmpeg is a final compatibility fallback for unsupported containers/codecs and muxing needs.

## Versioned C ABI

The initial ABI is declared in `Sources/LumaEditor/Engine/LumaEngine.h`. It uses opaque engine handles, fixed-width scalar types, explicit status codes, texture handles and frame metadata. C++ implementation details never cross the ABI.

The ABI currently proves compilation and Swift interop only. Media operations intentionally return `LUMA_ENGINE_UNSUPPORTED` until their implementations exist.

## Frame handoff

The target path is VideoToolbox decode to CVPixelBuffer, then CVMetalTextureCache mapping to a Metal texture. The C ABI receives a stable texture handle plus dimensions, pixel format and presentation timestamp. Do not copy pixel data through CPU memory and do not pass CVPixelBuffer ownership into C++.

Texture lifetime remains owned by the Swift adapter. The engine must not retain a texture beyond the documented frame lease.

## Decode and encode

- Decode with VTDecompressionSession first.
- Use VideoToolbox's software decode path when hardware acceleration is unavailable but the format remains supported.
- Use FFmpeg only when VideoToolbox cannot handle the media.
- Encode with VTCompressionSession for H.264/HEVC.
- A future software quality encode mode may be added after profiling.

## Audio

Swift owns AVAudioEngine nodes and device integration. C++ owns timeline audio scheduling and mix-plan evaluation. Keep audio callbacks real-time safe: no allocation, blocking locks, file I/O or UI work in render callbacks.

## Scheduling and cancellation

Decode and render work runs away from the main thread at utility/background QoS. Each seek/render request carries a cancellation token. New scrub requests cancel stale work; bounded queues apply back-pressure rather than accumulating obsolete frames.

## Memory policy

- Preview resolution is device-tiered; half-resolution or 720p-capped preview is the initial A11-class budget.
- Export uses composition output resolution.
- Preallocate reusable texture/frame pools.
- Keep decoded frame retention bounded and avoid multiple full-resolution decoded frames on low-memory devices.
- Generate timeline thumbnails at thumbnail resolution.
- Respond to memory warnings by dropping caches and reducing preview quality.
