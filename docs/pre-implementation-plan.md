# Astra Pre-Implementation Plan

**Status:** Proposed implementation contract. This document adds decisions and gates that must be resolved before feature implementation. It does not claim that any listed feature exists. After Effects (AE) is the behavioral reference where documented; Astra must use original code, assets, terminology where appropriate, and a mobile-first interaction model.

## 1. Executive direction

Build Astra as a composition-based motion-graphics editor, not a conventional clip editor with effects attached. The authoritative project model, evaluator, timeline timebase, render graph, and export pipeline must be shared across preview and final rendering.

The product should aim for broad functional parity with the core After Effects workflow, but not a literal desktop clone. Phone and tablet interaction must be designed around touch, limited memory, mobile GPU/codec capability, storage pressure, thermal limits, and application lifecycle interruptions.

### Product principles

1. **Correctness before feature count.** A smaller set of dependable tools is more valuable than a large menu of inconsistent features.
2. **One semantic engine.** Preview, export, thumbnails, proxies, and background renders must evaluate the same project semantics.
3. **Non-destructive by default.** Source media is never modified; edits are reversible; generated caches are disposable.
4. **Capability truthfulness.** A control is offered only when the active device/backend can perform it, or the UI clearly explains the limitation.
5. **Progressive disclosure.** Keep common operations immediate and advanced controls discoverable without permanently crowding the viewer.
6. **Deterministic time.** All edits, keyframes, markers, and audio synchronization use explicit rational timebases and stable rounding rules.
7. **Recoverability.** Interrupted editing, import, AI, and export operations must not corrupt the project or leave misleading partial output.
8. **Observable performance.** Every performance claim is tied to repeatable physical-device measurements.

## 2. AE behavior comparison and Astra decisions

The table records the behavior to study, the Astra implementation direction, and where Astra should intentionally differ. It is a research and design contract, not a claim of exact Adobe compatibility.

| Area | After Effects reference behavior | Astra direction and deliberate mobile adaptation |
|---|---|---|
| Project organization | Project panel organizes footage, folders, solids, compositions, and other project items. | A searchable Project/Assets browser with folders, smart filters, usage counts, missing-media status, and clear distinction between project items and timeline instances. |
| Composition model | Each composition has its own dimensions, frame rate, duration, and layer timeline; compositions can be nested. | First-class compositions with independent settings, nested graph, cycle detection, and a compact composition navigator. Composition settings remain independent from export settings. |
| Layers | Layers represent footage or generated sources and expose switches, transforms, effects, parenting, mattes, and timing. | Typed layer model, not a clip-only track. Layer types and available controls are explicit; switches are compact on phones and expandable on tablets. |
| Timeline | Layer bars, in/out points, switches, property tracks, keyframes, markers, work area, and time navigation. | Frame-accurate touch timeline with shared coordinate transform, precision mode, snapping, multi-select, trim/slip/stretch/split, reorder, and undo. Avoid gesture-only operations. |
| Parenting | A child inherits parent transforms relative to the parent; one parent can drive many children. | Transform hierarchy with cycle prevention, explicit parent-space/world-space conversion, and visible parent relationships. Validate transform math with nested rotations/scales and non-uniform scale. |
| Precomposition | Selected layers can be moved into a new composition and replaced by a nested composition layer; nested comps can be reused. | Native precompose/unprecompose workflows that preserve IDs, timing, transforms, audio, effects, and undo history. Never flatten unless the user explicitly chooses a render/proxy operation. |
| Keyframes | Per-property keys support temporal and spatial interpolation, hold/linear/Bezier behavior, and graph editing. | Typed keyframes with value/speed graphs, temporal ease, spatial paths, per-key interpolation, roving where meaningful, and deterministic evaluation. Touch handles need magnified precision editing. |
| Expressions | Expressions dynamically evaluate property values and can reference other properties and context. | Do not start with unrestricted JavaScript or arbitrary scripts. Define a small, versioned, sandboxed expression language with execution budgets, deterministic inputs, dependency tracking, and safe failure behavior. |
| Effects | Ordered effect stacks; effect parameters can be animated; masks/compositing options and adjustment layers affect render results. | Typed, versioned effect packages and parameters, deterministic ordering, isolated load failures, animatable values, per-effect bypass, and documented CPU/GPU parity. |
| Adjustment layers | Effects on an adjustment layer affect eligible layers below it in stacking order. | Explicit stack-range and render dependency semantics. Define behavior with hidden, soloed, 3D, matte, and nested layers before implementing the UI. |
| Masks and mattes | Animated mask paths and modes; alpha/luma track mattes; masks interact with effect and transform order. | Independent mask objects with path editing, feather/expansion, inversion, modes, track-matte references, and explicit render-order tests. |
| Shapes and text | Vector shape groups/operators, fills/strokes/gradients, text layout, animators, and path text. | Native vector and text scene graphs. Preserve editable text and paths. Define font fallback and missing-font substitution before shipping templates. |
| 3D | 3D layers, cameras, lights, depth, materials, and renderer-specific behavior. | Phase in 2.5D transforms first, then a clearly scoped 3D renderer. Do not label 2.5D as full 3D or expose unsupported material/camera controls. |
| Preview | Preview resolution/frame rate and region controls; cached frames and color-managed viewer. | Adaptive preview scheduler with explicit quality state, stale-frame rejection, frame stepping, dropped-frame diagnostics, and independent export quality. Playback smoothness is not inferred from export capability. |
| Caching | RAM, disk, media, footage/layer caches; cache indicators; reusable results across edits and sessions. | Bounded multi-tier caches with dependency-complete keys, persistent disk cache, explicit clear controls, per-layer cache status, and no cache dependency for project correctness. |
| Proxies | Lower-cost media can stand in for source media during preview or rendering according to proxy settings. | User-controlled proxy generation/attachment, clear proxy/source indicators, proxy resolution/codec settings, and explicit source-vs-proxy policy for final export. |
| Render queue | Queue items expose settings, output path, progress, status, estimated size, and post-render actions. | Durable job queue with progress, cancel, retry, error report, output validation, history, and optional import result. Pause/resume is exposed only if the underlying encoder can safely resume. |
| Export | Render settings and output modules separate rendering quality from composition settings; Media Encoder supports additional queue workflows. | Quick Export and Advanced Export. Negotiate complete encoder/container configurations at runtime; validate actual output metadata. |
| Project portability | Collect Files gathers project dependencies and can include proxies. | Package/collect project workflow with dependency report, copy/link policy, checksums, missing asset detection, and safe relinking. |
| Color | Project/display color management, working space, bit depth, linearization, and output interpretation matter. | Explicit working/output color spaces, transfer functions, bit depth, alpha mode, and HDR capability. SDR 8-bit is baseline; HDR is gated end-to-end. |
| Audio | Audio layers, waveform, preview, effects, and property automation. | Dedicated real-time-safe audio graph, sample-accurate timing, waveform cache, automation, scrubbing policy, and export sync validation. |
| Performance diagnostics | Composition profiling and cache indicators help locate expensive layers/effects. | Per-layer/effect cost diagnostics, decode/GPU/CPU timing, cache hit rates, memory and thermal state. Diagnostics must not expose private media content. |

Primary Adobe references are listed in [Research](research.md) and in the source list at the end of this document.

## 3. Additional product systems to plan now

### 3.1 Project lifecycle and recovery

- Autosave on a bounded interval and after meaningful transactions, with a user-configurable policy.
- Transactional project edits and atomic save/replace.
- Recovery journal or checkpoint system that can restore after process termination or device restart.
- Save-state indicators: saved, saving, unsaved, recovery available, and save failed.
- Project open validation with a report for missing media, missing fonts, unavailable effects, unsupported features, and migrations.
- Backup before schema migrations; rollback on failure.
- Project duplication and portable collection must not duplicate external media unless the user chooses to embed it.
- Project deletion must never silently delete original source media.

**AE comparison:** AE has project save/recovery and Collect Files workflows. Astra should make recovery and dependency collection more explicit and mobile-safe, with a visible recovery state and a clear asset ownership policy.

### 3.2 Asset and media pipeline

- Import through platform document pickers and security-scoped access where required.
- Probe media before decoding: container, streams, codec, profile, dimensions, frame rate, variable-frame-rate behavior, rotation metadata, color metadata, audio layout, duration, and estimated resource cost.
- Keep asset identity separate from timeline layer instances.
- Preserve original media; create proxies and thumbnails as derived assets.
- Detect relinked files using stable IDs where available, file metadata, and optional content hashes.
- Support image sequences and still-image duration policies.
- Handle variable-frame-rate footage with a normalized presentation timestamp map; never assume source frame number equals composition frame number.
- Provide import diagnostics and unsupported-format reasons.
- Establish a codec/license review before bundling third-party decoders.

**AE comparison:** AE's Project panel and footage interpretation workflow separate imported footage from its uses in compositions. Astra should preserve that distinction and add mobile-focused storage and access-permission diagnostics.

### 3.3 Command, undo, and transaction model

- Every user-visible edit is a typed command with validated preconditions and reversible state.
- Group related gestures into one logical undo step; avoid one undo per pointer movement.
- Support undo/redo across timeline, viewer, property inspector, effects, masks, audio, and project organization.
- Define command serialization only for recovery/history where safe; do not persist transient UI events as project semantics.
- Multi-object edits must be atomic: either all selected objects change or none do.
- Undo must restore cache validity when the prior render result remains reusable.

**AE comparison:** AE exposes broad undo/redo across editing operations. Astra should match the mental model while grouping touch gestures into coherent, predictable undo units.

### 3.4 Color and image pipeline

- Define project working color space separately from display color space and export color space.
- Specify linear-light operations versus gamma-encoded operations for compositing and effects.
- Define premultiplied versus straight alpha at every engine boundary.
- Specify bit depth and intermediate texture formats by capability tier.
- Preserve source color metadata and define conversion/override behavior.
- Add reference fixtures for gradients, skin tones, saturated colors, alpha edges, and HDR-to-SDR mapping.
- Avoid claiming HDR support until import, render graph, preview display, encoder, muxer, metadata, and playback validation all pass.

**AE comparison:** AE exposes working-space and linearization choices because render math changes visible output. Astra should make advanced controls accessible but give users a safe, explicit default and avoid silent color-space changes.

### 3.5 Audio system

- Audio sample time is independent of video frame time; use integer sample positions and explicit resampling.
- Define track gain, pan, mute/solo, channel mapping, automation, effect order, and bus routing.
- Keep the audio callback allocation-free and lock-free where practical.
- Define audio scrubbing, preview latency, monitoring, and behavior when video drops frames.
- Validate A/V sync over long exports and mixed source sample rates.
- Add waveform cache invalidation and silence detection.

**AE comparison:** AE supports audio layers and property animation, but Astra should provide a more focused audio workspace for mobile editing without pretending to be a full DAW.

### 3.6 Templates, presets, and interchange

- Separate project templates, composition presets, animation presets, effect presets, and export presets.
- Version each preset schema and declare dependencies.
- Define import/export scope for image sequences, XML/EDL-like timelines, FFX, AEP, and other interchange formats only after format research and fixture availability.
- Treat FFX and AEP as different formats with separate parser projects.
- Preserve unsupported records where feasible; never silently discard unknown data.
- Do not promise native AEP compatibility until independently validated against a documented fixture suite.

**AE comparison:** AE supports animation presets and project interchange within its ecosystem. Astra should prioritize reliable media/timeline interchange and a documented preset format before attempting broad AEP compatibility.

### 3.7 Plugin and effect security

- Begin with declarative effect manifests and sandboxed shader execution, not arbitrary native plugin loading.
- Version the ABI and manifest separately.
- Validate package size, paths, hashes, parameter schemas, resource declarations, and backend requirements.
- Isolate a failed effect so unrelated effects and projects remain usable.
- Add per-effect time/memory budgets and GPU watchdog-safe behavior.
- Require explicit permissions and signing/provenance for any future executable extension.
- Define compatibility and deprecation policy before publishing a public plugin SDK.

**AE comparison:** AE's extensibility is powerful but has desktop plugin and scripting complexity. Astra should begin with safer declarative packages and expand only when isolation, permissions, and compatibility are enforceable.

### 3.8 AI subsystem

- AI is optional and must never block core editing, saving, preview, or export.
- Prefer on-device GPU/NPU execution when the exact model is supported and benchmarked; fall back to CPU/XNNPACK when safe.
- Disable AI completely on devices that cannot meet a model's memory, latency, thermal, or compatibility budget.
- Load models on demand and release them under memory pressure.
- Keep inference cancellation, progress, and result provenance visible.
- Do not send user media to a cloud service without explicit opt-in and disclosure.
- Every model requires provenance, license, integrity hash, supported runtime/provider, input/output contract, quality metrics, and physical-device benchmarks.

**AE comparison:** AI-assisted capabilities such as subject isolation, tracking, and content-aware operations can inform the roadmap, but Astra should expose them as optional tasks with clear device capability and privacy states rather than silently relying on cloud services.

### 3.9 Accessibility and input parity

- Define touch, stylus, pointer, keyboard, VoiceOver, and TalkBack behavior for every major workspace.
- Provide accessible alternatives to drag-only, swipe-only, and long-press-only actions.
- Add keyboard shortcuts and pointer context menus on tablets where supported.
- Respect dynamic text, contrast, reduced motion, safe areas, and orientation changes.
- Define localization rules for timecode, decimal input, units, and filenames.

**AE comparison:** AE is designed around desktop pointer and keyboard workflows. Astra must preserve equivalent operation access while making touch gestures discoverable and reversible.

### 3.10 Diagnostics and supportability

- Local diagnostics page with app/build version, OS, GPU backend, encoder capabilities, storage, memory, cache, and recent non-sensitive errors.
- Exportable diagnostic bundle with user review and redaction before sharing.
- Crash recovery and error reports must avoid project names, file paths, media content, and credentials unless explicitly included by the user.
- Every unsupported capability should expose a concise reason and, where useful, a safe alternative.

## 4. Core contracts to freeze before feature work

The following contracts have high downstream impact. Write tests and architecture decision records before building feature UI around them.

| Contract | Required definition | Blocking risk if deferred |
|---|---|---|
| Timebase | Rational frame rates, integer ticks, rounding, negative/pre-roll time, source timestamps, audio samples | Timeline drift, broken keyframes, A/V sync errors |
| Composition graph | IDs, nesting, cycles, render dependency order, work area, duration semantics | Incorrect precomps and render order |
| Layer transforms | Anchor/position/scale/rotation, coordinate spaces, parent matrices, pixel aspect | Incorrect parenting and spatial animation |
| Property model | Types, units, defaults, ranges, precision, keyframe capability, serialization | UI/engine disagreement and migration pain |
| Animation | Temporal/spatial interpolation, Bezier representation, tangent semantics, hold/roving behavior | Graph editor and render disagreement |
| Effect contract | Manifest, parameter schema, ordering, color/alpha contract, resource limits, failure isolation | Incompatible effects and renderer instability |
| Render graph | Pass dependencies, resource formats, alpha, color, temporal history, invalidation | Preview/export mismatch and cache corruption |
| Media timestamps | VFR normalization, seeking, rotation, color metadata, audio/video clocks | Stutter, incorrect trims, sync drift |
| Project persistence | Package layout, DB schema, atomic save, journaling, migration, recovery | Project loss or unreadable upgrades |
| Export contract | Capability tuple, render settings, encoder/muxer, cancellation, validation, partial cleanup | Unsupported settings and corrupt files |
| Platform bridge | ABI versioning, handle ownership, thread rules, cancellation, error mapping | JNI/ObjC++ crashes and lifecycle leaks |
| Capability registry | Runtime GPU, codec, memory, thermal, AI, and feature limits | False support claims and device crashes |

## 5. Required planning-first sequence

The user has explicitly selected a planning-first workflow. Do not begin engine implementation or feature coding until the research and UI specifications have been reviewed and approved.

### Phase A: After Effects research and interchange first

1. Research AEP, AEPX, AET, and FFX as separate formats.
2. Receive and inspect the user's AEP sample; record file hash, size, version markers, chunk tree, and all safely recoverable semantics.
3. Build a controlled fixture matrix from simple to advanced projects and presets.
4. Research AE feature behavior subsystem by subsystem: project organization, compositions, layers, transforms, parenting, precomposition, keyframes, graph editor, expressions, effects, adjustment layers, masks, mattes, shapes, text, 3D, audio, color, preview, caches, proxies, render queue, and export.
5. Record exact behavior, parameters, defaults, units, ranges, timing, ordering, and edge cases with sources and confidence.
6. Define AEP/FFX parser boundaries, canonical interchange model, unknown-data preservation, compatibility tiers, import diagnostics, and security requirements.
7. Produce a research sign-off checklist. No feature enters UI design without a researched behavior contract.

**Exit criteria:** AEP/FFX research document, sample analysis, format coverage matrix, prioritized AE feature inventory, and unresolved questions reviewed.

### Phase B: Complete UI/UX specification

1. Design Home, Projects, import flow, compatibility report, missing-media relink flow, and project browser.
2. Design the full composition workspace, viewer, timeline, layer/property inspector, effects, masks, graph editor, audio, export, and settings.
3. Specify phone/tablet responsive behavior, orientation, safe areas, touch/stylus/pointer/keyboard interactions, accessibility, and gestures.
4. Define all UI states: empty, loading, parsing, importing, unsupported, partial success, missing dependencies, error, recovery, and cancellation.
5. Map every researched AE behavior to an Astra UI affordance and document deliberate mobile adaptations.
6. Produce screen inventory, navigation map, interaction flows, design tokens, component library, and annotated screen specifications.
7. Review the complete UI plan before implementation.

**Exit criteria:** Complete screen/flow specification and AE-to-Astra interaction matrix approved. UI must not invent behavior that the research has not defined.

### Phase C: Engine and data-model specifications

1. Freeze canonical project, composition, layer, property, animation, effect, media, audio, color, and render semantics.
2. Specify AEP/AEPX/FFX adapters and the shared canonical interchange model.
3. Specify timebase, transform spaces, interpolation, effect ordering, render graph, cache invalidation, and preview/export parity.
4. Specify project persistence, undo/redo, autosave, recovery, migrations, asset ownership, and dependency packaging.
5. Specify media probing, decode, timestamps, proxy policy, audio synchronization, encoder negotiation, and export validation.
6. Specify AI capability tiers, plugin security, diagnostics, and device capability registry.
7. Create architecture decision records and acceptance tests before implementation.

**Exit criteria:** Engine module contracts, data schemas, dependency/licensing decisions, failure models, test fixtures, and performance budgets approved.

### Phase D: Platform proof and implementation readiness

Only after Phases A-C are reviewed:
- Verify repository state, branch protections, CI permissions, and release workflow.
- Add minimal CMake/C++20 and Kotlin Multiplatform application shells.
- Prove the Compose Multiplatform UI can launch and exchange data with the native engine on both iOS and Android.
- Prove Metal initialization on iOS and Vulkan detection/initialization plus GLES fallback on Android.
- Verify the actual iOS unsigned IPA packaging route. An unsigned app bundle can be packaged for later signing; it is not directly installable until signed. Do not require Apple signing secrets for the unsigned workflow.
- Verify Android keystore workflow and keep private signing material outside Git history.
- Add CI build/test jobs before feature implementation.

**Exit criteria:** clean checkout builds the empty app shells and native library on both platforms; a minimal native call succeeds; graphics surfaces initialize; release packaging is documented and reproducible.

### Phase E: Implementation gates

### Gate 1: Engine semantics

- Verify the current repository state, branch protections, CI permissions, and release workflow.
- Add minimal CMake/C++20 and Kotlin Multiplatform application shells.
- Prove the Compose Multiplatform UI can launch and exchange data with the native engine on both iOS and Android.
- Prove Metal initialization on iOS and Vulkan detection/initialization plus GLES fallback on Android.
- Verify the actual iOS unsigned IPA packaging route. An unsigned app bundle can be packaged for later signing; it is not directly installable until signed. Do not require Apple signing secrets for the unsigned workflow.
- Verify Android keystore workflow and keep private signing material outside Git history.
- Add CI build/test jobs before feature implementation.

**Exit criteria:** clean checkout builds the empty app shells and native library on both platforms; a minimal native call succeeds; graphics surfaces initialize; release packaging is documented and reproducible.

### Gate 1: Engine semantics

- Finalize timebase, project IDs, composition/layer/property models, render-order rules, and command/undo model.
- Finalize project package, SQLite schema, save/recovery, migrations, and asset ownership.
- Add deterministic unit, round-trip, migration, fuzz, and crash-recovery tests.

**Exit criteria:** create, edit, save, close, reopen, recover, and migrate a test project without loss or time drift.

### Gate 2: Rendering and media

- Audit Aether Rendering/Aether Editor before deciding reuse, port, or rewrite.
- Build renderer resource lifecycle and one backend at a time.
- Add a CPU/reference implementation for deterministic semantic tests where practical; it is not a promise of production CPU rendering performance.
- Implement source decode, timestamp normalization, simple compositor, transforms, alpha, and basic effects.
- Add bounded cache, proxy generation, stale-frame rejection, and memory-pressure handling.

**Exit criteria:** deterministic golden frames on supported backends; stable scrubbing and playback on the low-end device baseline; no unbounded memory growth.

### Gate 3: Editing and animation

- Implement layer operations, parenting, precompose, masks/mattes, keyframes, graph editor, and undo.
- Build timeline and viewer UI against the frozen engine contracts.
- Add gesture/accessibility and large-project regression tests.

**Exit criteria:** representative multi-layer projects can be edited, animated, undone, saved, reopened, and rendered consistently.

### Gate 4: Effects, audio, and export

- Implement effect package isolation and priority effects.
- Implement audio graph and sample-accurate synchronization.
- Implement encoder negotiation, Quick/Advanced Export, render queue, and final output validation.

**Exit criteria:** export matches preview semantics within defined tolerances, output metadata is correct, cancellation cleans partial files, and jobs survive app interruptions according to documented policy.

### Gate 5: Advanced features

- Add advanced masks/roto, 3D, expressions, tracking, AI, interchange, templates, and plugins in measured priority order.
- Each feature gets a specification, reference fixtures, device capability policy, failure modes, and tests before UI is marked complete.

**Exit criteria:** each advanced feature has independent acceptance evidence and cannot destabilize core editing.

## 6. Initial release scope recommendation

### Required for first usable editor

- Project browser, create/open/duplicate/rename/delete, autosave and recovery.
- Composition settings and media import.
- Image/video/audio/solid/text/basic shape layers.
- Multi-layer timeline with frame-accurate trim, move, split, reorder, visibility, lock, and undo.
- Transform controls and basic keyframes with linear/hold/Bezier interpolation.
- Core compositor, alpha, blend modes, basic masks, and a curated effect set.
- Audio playback/mix and A/V-synchronized export.
- Adaptive preview, thumbnails, proxies, diagnostics, and bounded caches.
- H.264 export on validated devices, with HEVC where validated; MP4 as baseline container.
- Render queue, progress, cancellation, retry, output validation, and export history.

### Follow-up after core stability

- Full value/speed graph editing and spatial paths.
- Precompose, parenting, adjustment layers, track mattes, advanced masks.
- Expanded effect catalogue, presets, text animators, shape operators.
- Additional codecs/containers and 10-bit/HDR.
- 3D camera/light/material workflows.
- Expressions, tracking, rotoscoping, AI tools, plugin SDK, and broad interchange.

Do not delay the first usable editor by implementing every AE subsystem at once. Preserve architecture seams so later capabilities do not require replacing the project model or render graph.

## 7. Performance and quality budgets

Before public performance claims, define and measure budgets for:
- UI frame time and input latency.
- Preview frame time and dropped-frame rate by workload.
- Scrub-to-frame latency.
- Decode and GPU render time.
- Peak app RAM and GPU memory.
- Cache disk usage and eviction behavior.
- Export throughput, thermal throttling, and battery drain.
- Import duration and peak memory.
- Project open/save/recovery latency.
- AI inference latency and peak working set.

Benchmark cold and warm caches separately. Test representative compositions: single clip, multi-layer, effects-heavy, nested comps, text/shapes, masks/mattes, audio mix, 4K sources, 120 FPS output, and AI. Record median and P95 on physical devices. The 4K/120 target is an export capability goal, not a guarantee of real-time 4K/120 preview.

## 8. Decisions intentionally not made yet

Do not guess these in code. Run a spike or gather evidence, then record an ADR:
- Exact Compose Multiplatform and Kotlin versions and iOS interop strategy.
- C++ standard library/NDK and Apple toolchain versions.
- Shader authoring language and cross-compilation toolchain.
- Media probing/decoding libraries and redistribution licenses.
- Expression language and sandbox implementation.
- Project package archive format and default media-linking policy.
- GPU cache/resource budget policy per device tier.
- Full 3D scope and renderer feature tiers.
- AEP/FFX interchange scope and parser evidence.
- Plugin execution model beyond declarative effects.
- Cloud sync/account scope and conflict resolution.
- Telemetry and diagnostic upload policy.

## 9. Adobe reference sources

These official references support the behavioral comparisons above. They describe Adobe products; they do not imply Astra uses Adobe code or has equivalent behavior.

- [After Effects workflows](https://helpx.adobe.com/after-effects/desktop/get-started/understand-after-effects-workflow/workflows.html) — import, organize, compose, animate, effects, preview, and render/export workflow.
- [Layer properties and parenting](https://helpx.adobe.com/after-effects/desktop/work-with-layers/layer-properties/layer-properties.html) — parent/child transform relationships.
- [Precomposing, nesting, and pre-rendering](https://helpx.adobe.com/after-effects/desktop/work-with-compositions/precomposing-and-nesting/precomposing-nesting-pre-rendering.html) — composition nesting, reuse, and render replacement.
- [Memory and storage](https://helpx.adobe.com/after-effects/desktop/memory-storage-performance/memory-and-storage/memory-storage1.html) — RAM/disk/media caches and cache indicators.
- [Composition profiler](https://helpx.adobe.com/after-effects/desktop/work-with-compositions/composition-profiler/composition-profiler.html) — performance analysis, proxies, and pre-rendering.
- [Rendering and exporting](https://helpx.adobe.com/after-effects/desktop/render-and-export/basics-of-rendering-and-exporting/basics-rendering-exporting.html) — render queue, output modules, queue status, and output settings.
- [Adobe Media Encoder queue](https://helpx.adobe.com/media-encoder/desktop/encoding-and-exporting/encode-export-video-audio.html) — missing dependencies and queue diagnostics.
