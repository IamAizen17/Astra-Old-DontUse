# Architecture and Product Decision Log

Record consequential decisions with date, context, alternatives, consequences, and status. New decisions supersede old ones explicitly; do not silently rewrite history.

## ADR-0001: Product identity

- **Date:** 2026-12-11
- **Decision:** Product name is Astra Video Editor.
- **Context:** User renamed the project from Aether.
- **Consequences:** New repository and documentation use Astra naming. Legacy Aether project names remain in historical references where needed.

## ADR-0002: One native engine language

- **Date:** 2026-12-11
- **Decision:** Use C++20 as the sole native engine language. Do not introduce Rust into the engine.
- **Context:** Reduce cross-language integration, FFI, build, debugging, and ownership complexity.
- **Consequences:** Native core, rendering, media, audio, export, effects and AI orchestration are C++20. Platform adapters may use Objective-C++ and JNI glue; the shared app UI remains Kotlin.

## ADR-0003: Shared mobile UI

- **Date:** 2026-12-11
- **Decision:** Kotlin + Compose Multiplatform for shared iOS and Android application UI.
- **Consequences:** Native engine must expose stable, narrow interfaces to platform application layers.

## ADR-0004: Graphics backends

- **Date:** 2026-12-11
- **Decision:** Metal on iOS/iPadOS. Vulkan preferred on Android with OpenGL ES fallback based on runtime capabilities.
- **Consequences:** No OpenGL ES renderer on iOS. Do not use MoltenVK as the primary iOS renderer. Backend feature negotiation and conformance tests are mandatory.

## ADR-0005: Desktop is a future target

- **Date:** 2026-12-11
- **Decision:** Mobile is the initial product target; desktop support is future work.
- **Consequences:** Keep project semantics, composition, timeline, effect model, and render graph platform-independent.

## ADR-0006: Independent After Effects-inspired implementation

- **Date:** 2026-12-11
- **Decision:** Research public After Effects documentation and community workflows to build broad functional parity with original Astra code and assets.
- **Consequences:** Reproduce documented functionality and behavior where feasible; do not copy Adobe proprietary source, protected assets, branding, or artwork. Record unknowns and differences.

## ADR-0007: Rendering reuse audit before porting

- **Date:** 2026-12-11
- **Decision:** Audit Aether Rendering and Aether_Editor before selecting reusable rendering code.
- **Consequences:** No speculative copy/rewrite before source, license, tests, and architecture are inspected. See `docs/rendering-reuse.md`.
