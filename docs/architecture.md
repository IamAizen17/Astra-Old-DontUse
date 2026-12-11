# Astra Architecture

**Status:** Proposed architecture baseline. Update this document when a decision is validated or changed. The repository's implementation may not yet match this specification.

## 1. Product architecture

Astra has three major layers:

1. **Application:** Kotlin + Compose Multiplatform. Owns navigation, workspaces, touch interaction, accessibility, UI state, and platform lifecycle integration.
2. **Native engine:** C++20. Owns project semantics, composition evaluation, timeline, animation, rendering, media, effects, audio, export, and AI orchestration.
3. **Platform adapters:** Objective-C++/Apple frameworks on iOS and JNI/Android NDK/framework adapters on Android. They expose narrow, versioned interfaces and own platform resource translation.

The engine must not depend on Compose or UI framework types.

## 2. Native engine modules

| Module | Responsibilities |
|---|---|
| Core | Errors, IDs, logging, task scheduling, cancellation, diagnostics |
| Project | Project lifecycle, assets, persistence, migration, recovery |
| Composition | Composition graph, nested comps, layer ordering, evaluation |
| Timeline | Timebase, tracks/layers, edits, markers, snapping, work area |
| Animation | Properties, keyframes, temporal/spatial interpolation, expressions |
| Graphs | Value/speed graph data and editing math |
| Rendering | Render graph, compositor, transforms, color/alpha, scheduling |
| RHI | Renderer abstraction, resources, command submission, fences |
| Backends | Metal, Vulkan, Android OpenGL ES fallback |
| Media | Probe, decode, import, proxies, thumbnails, timestamps |
| Effects | Manifest, package validation, parameters, execution, diagnostics |
| Audio | DSP graph, mixer, automation, effects, output adapters |
| Export | Render queue, frame scheduling, encoding, muxing |
| AI | Model registry, provider selection, inference orchestration |
| Interchange | Import/export adapters, FFX/AEP research and conversion |
| Tests | Unit, integration, fuzz, golden image, backend, performance |

## 3. C++ and application boundary

Keep a stable boundary between Kotlin and C++.

- Prefer a C ABI or narrowly scoped JNI/Objective-C++ adapters.
- Use opaque handles for engine objects.
- Use fixed-width integers and versioned structs.
- Every buffer has explicit ownership, lifetime, size, and mutability rules.
- Errors use stable numeric codes plus diagnostic text.
- No C++ exceptions cross the boundary.
- Avoid high-frequency fine-grained JNI/FFI calls. Batch property updates and frame requests.
- Do not expose STL containers, templates, C++ classes, or platform GPU objects to Kotlin.
- Make callbacks thread-safe and cancellation-aware.
- Define which thread may create, mutate, and destroy each handle.

The exact bridge mechanism may differ by platform while the engine-facing contract remains consistent.

## 4. Time and composition model

- Use integer ticks or frame-addressed time with an explicit rational timebase.
- Store frame rate as a rational numerator/denominator, not a floating-point approximation.
- Convert to seconds only at API or display boundaries.
- Distinguish composition time, layer-local time, source-media time, and audio sample time.
- Make time remapping an explicit mapping function.
- Define deterministic rounding and boundary behavior for trims, keyframes, and frame selection.
- A composition contains ordered layers; each layer has one source or generator and independent in/out timing, transform, blend, masks, effects, and properties.
- Nested compositions are graph nodes with cycle detection and explicit evaluation rules.

## 5. Render graph

Conceptual pipeline:

`Composition -> Time Evaluation -> Layer Evaluation -> Source Decode -> Masks -> Effects -> Transform -> Blend/Composite -> Output`

This is a logical model, not a universal fixed pass order. Actual order must match the feature's semantics and documented render-order rules. Some layers and effect types require special ordering, temporal history, or intermediate targets.

Render graph requirements:

- Declare inputs, outputs, resource formats, dimensions, color spaces, alpha modes, and dependencies.
- Detect invalid cycles and unsupported resource edges.
- Support partial invalidation and dependency-aware caching.
- Reuse intermediate resources safely.
- Separate graph construction from backend command recording.
- Allow preview quality and export quality policies without changing composition meaning.
- Track GPU fences before resource reuse/destruction.

## 6. Preview scheduler and cache

Use a bounded, deadline-aware scheduler:

1. Prioritize the current playhead frame.
2. Cancel obsolete requests and reject stale completions.
3. Decode only the media needed by the requested frame.
4. Reuse valid decoded frames and render intermediates.
5. Pre-render likely upcoming frames within a strict memory budget.
6. Lower preview resolution or quality when measured pressure requires it.
7. Recover quality only after stable headroom.
8. Handle OS memory warnings and app lifecycle transitions.

Cache tiers:

- GPU texture/render target cache.
- RAM decoded-frame cache.
- Disk proxy/cache for regeneratable data.
- Thumbnails, waveforms, and media metadata.
- AI inference result cache.

A cache key must include every semantic input that can affect output: source identity/version, composition revision, frame timestamp, output dimensions, color/alpha configuration, effect graph and parameters, transform state, renderer/shader version, and relevant temporal history. Cache invalidation must follow dependency changes. Caches are bounded and disposable; project data is not.

## 7. Preview and export consistency

Preview and export use the same composition evaluator and render graph semantics. They may use different scheduling, resolution, precision, caching, and hardware encoding policies.

- Preview may drop frames to remain interactive.
- Export must process the requested frame range deterministically.
- Export must not silently use preview proxies when original media is required.
- Render settings explicitly define dimensions, frame rate, color, alpha, audio, codec, bitrate/quality, and container.
- Export validates the resulting stream and records diagnostics.

## 8. Graphics backend strategy

### Apple

- Metal is the only GPU rendering API for iOS/iPadOS.
- Use Metal textures, command queues/buffers, fences/events, and explicit resource lifecycle.
- Use VideoToolbox for supported hardware decode/encode.
- Use Core ML only for supported model/provider paths; CPU fallback remains necessary.

### Android

- Prefer Vulkan when runtime feature detection confirms required support.
- OpenGL ES is a fallback for supported Android devices.
- Detect API version, extensions, formats, limits, synchronization, and compute capability at runtime.
- Do not infer Vulkan support from Android API level alone.
- Use MediaCodec for supported decode/encode; distinguish decoder and encoder capabilities.
- Use NNAPI where supported and beneficial; maintain CPU fallback.

### Shared

- Keep RHI capabilities explicit.
- Use feature tiers and capability negotiation rather than assuming all backends implement every feature.
- Build backend conformance tests and golden-image comparisons.
- No OpenGL ES renderer on iOS; no MoltenVK as the primary iOS backend.

## 9. Shader and effect architecture

The initial proposal is a constrained portable GLSL authoring subset with backend-specific compilation. This is not yet a locked compiler implementation.

- Vulkan consumes SPIR-V.
- Metal consumes MSL, generated or authored through a validated path.
- OpenGL ES consumes GLSL ES source compatible with the target profile.
- SPIRV-Cross can assist translation but does not guarantee arbitrary Vulkan GLSL semantics map to Metal/ESSL.
- Define resource-binding abstractions, supported data types, texture sampling rules, precision, control-flow limits, and feature restrictions.
- Validate every shader against every advertised backend.
- Allow native backend implementations for performance-sensitive or unsupported portable features.
- Effect metadata and parameter semantics remain backend-independent.

## 10. Media and audio

Media decode is asynchronous and timestamp-aware. Prefer platform hardware decoders when format/profile/level and output requirements are supported; otherwise use an approved software path.

FFmpeg may be used selectively after codec configuration and license review. Do not assume hardware decode or encode is supported merely because a codec name is recognized.

Audio DSP is a dedicated C++ subsystem. Real-time callbacks must not allocate, block, perform I/O, or run inference. Use preallocated buffers, lock-free or bounded communication, and native output adapters.

## 11. AI runtime

- ONNX Runtime is the primary model execution abstraction.
- Negotiate execution providers at runtime.
- Apple: evaluate Core ML provider and native model conversion paths.
- Android: evaluate NNAPI and CPU/XNNPACK paths.
- Validate operator support, tensor layouts, quantization, memory, latency, and output consistency.
- Load models on demand, enforce memory budgets, unload inactive models, and support cancellation.
- Cloud inference is optional and must not be required for core editing.

AI provider selection is GPU/accelerator-first only when the model's complete operator and tensor requirements are supported and benchmarked. CPU/XNNPACK fallback is required for models that have a qualified CPU implementation. If neither provider can meet the model's memory, thermal, and latency budget, the capability policy may disable all AI features on that device while leaving standard editing fully operational. See [AI Research](ai-research.md) for the tiering and fallback rules.

## 12. Persistence and project package

Proposed package contains a manifest, SQLite database, assets, and regeneratable metadata. See [Project Format](project-format.md).

- SQLite WAL, foreign keys, transactions, schema versioning, migrations, and integrity checks.
- Do not put regeneratable cache blobs in the database.
- Use atomic save/replace and crash recovery.
- Never serialize GPU handles or device-specific transient state.
- Use stable asset IDs and content hashes where useful.
- Validate package paths, sizes, hashes, and archive limits.

## 13. Build and test strategy

- CMake + Ninja for native engine.
- Gradle for Android and Kotlin Multiplatform.
- Xcode toolchain and Objective-C++ adapters for Apple.
- GoogleTest or equivalent for C++ unit/integration tests.
- Sanitizers, fuzzing, static analysis, formatting, and dependency/license audits.
- Golden-frame tests for render behavior.
- Physical-device benchmarks for performance claims.

Exact versions and commands must be recorded once build configuration exists.
