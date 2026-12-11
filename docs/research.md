# After Effects Research

This document is the research index and feature-behavior notebook for Astra's After Effects parity work.

## 1. Research objective

Study public After Effects documentation, public Adobe community discussions, publicly available tutorials, and reproducible observable workflows. Extract behavior and requirements for an independent implementation.

Research must answer:
- What does the feature do?
- How does a user create, configure, animate, preview, and export it?
- What parameters, defaults, units, ranges, and interpolation rules are documented?
- What is its render order and interaction with other systems?
- What edge cases and failure modes exist?
- What do users report as missing, confusing, slow, or unreliable?
- What is the Astra data model, UI, engine implementation, and test plan?

The full feature inventory is a research program. This document does not claim every feature or parameter has already been investigated.

## 2. Research evidence standard

For each finding record:
- Source URL and title.
- Source type: official documentation, community forum, tutorial, observed workflow, benchmark, or sample.
- Publication/update date and software version, if available.
- Exact feature or parameter discussed.
- Observation versus interpretation.
- Confidence: high, medium, low, or unverified.
- Astra implementation proposal.
- Open questions and regression tests.

Prioritize current official documentation for current behavior. Use older PDFs and forum posts for historical context only. Forum posts are user reports, not authoritative product specifications.

## 3. After Effects product workflow

The official high-level workflow is:
1. Import and organize footage.
2. Create, arrange, and composite layers in compositions.
3. Modify and animate layer properties.
4. Add effects and modify effect properties.
5. Preview.
6. Render and export.

Astra should preserve this composition-oriented workflow while optimizing interaction for mobile.

A composition contains layers such as footage, audio, text, vector graphics, still images, lights, and nested compositions. Layers are arranged spatially and temporally, and transparency/compositing determines how they combine. Nested compositions and precompositions organize complex projects.

Render order is semantically important. Adobe documents layer/effect ordering and adjustment-layer behavior; Astra must model these explicitly rather than approximating them with a simple clip stack.

## 4. Feature research matrix

| Domain | Research scope | Astra implementation area |
|---|---|---|
| Projects | Project items, folders, dependencies, save/recovery | Project |
| Compositions | Dimensions, frame rate, pixel aspect, nesting, work area | Composition |
| Footage | Import, interpretation, proxies, stills, sequences | Media |
| Layers | Types, switches, ordering, parenting, in/out | Composition/Timeline |
| Transforms | Anchor, position, scale, rotation, opacity | Animation/Rendering |
| Keyframes | Temporal/spatial interpolation, easing, roving | Animation |
| Graph editor | Value graph, speed graph, handles, axes | Graphs/UI |
| Expressions | Property access, evaluation, controls, errors | Expression runtime |
| Effects | Parameters, order, masks, compositing options, presets | Effects |
| Masks | Paths, modes, feather, expansion, tracking | Masks |
| Mattes | Alpha/luma track mattes and layer dependencies | Compositor |
| Shapes | Paths, operators, fills, strokes, gradients | Shapes |
| Text | Fonts, character/paragraph, animators, path text | Text |
| 3D | Layers, cameras, lights, materials, renderer modes | 3D |
| Tracking | Motion tracking, stabilization, object tracking | Tracking |
| Roto | Roto Brush, segmentation, matte refinement | AI/Tracking |
| Color | Bit depth, linear workflow, profiles, HDR | Color |
| Audio | Layers, keyframes, effects, preview, output | Audio |
| Preview | Caching, frame scheduling, resolution, playback | Rendering |
| Export | Queue, formats, codecs, output modules | Export |
| Automation | Scripting, expressions, presets, templates | Automation |
| AI | Object matte, content-aware fill, assisted tools | AI |

Each row needs dedicated research notes, implementation status, and tests. Use `docs/effects-research.md` for individual effect entries and `docs/ai-research.md` for model/AI work.

## 5. Initial confirmed workflow findings

### Composition model

Adobe's composition documentation describes a composition as a framework with its own timeline and multiple layers. Complex projects can nest compositions and precompose layers. Only the composition frame is part of the rendered output; offstage layer extents remain useful for positioning.

Astra requirements:
- First-class composition entity with independent frame rate, dimensions, pixel aspect, duration, and color settings.
- Layer source and layer timing are distinct.
- Nested composition graph with cycle protection.
- Viewer pasteboard and composition-frame boundary.
- Precompose operation preserves editable child layers.
- Render only the defined output region unless an effect requires explicit expanded bounds.

### Layer model

After Effects layers can be footage-based or generated, including text, shape, camera, light, adjustment, and null layers. A layer is not simply a clip on a conventional track.

Astra requirements:
- Layer is an independent composition object with one source/generator.
- Timeline duration and source-media duration are distinct.
- Layer switches and property groups are typed.
- Layer order and render dependencies are explicit.
- Adjustment layers affect eligible layers beneath according to stack order.

### Effects and presets

Effects are ordered operations. Changing effect order can change output. Adjustment layers apply their effects to eligible layers beneath. Effect properties include compositing options in documented cases. Animation presets can include property settings, keyframes, effects, and expressions; FFX is the preset file extension.

Astra requirements:
- Deterministic ordered effect stack.
- Typed parameters with defaults, ranges, units, and animation capability.
- Effect-level opacity/blend-with-original where supported.
- Effect masks/compositing options where supported.
- Presets represent more than static parameter snapshots when they contain animation or expressions.
- Do not claim FFX conversion support without fixture-based parser tests.

## 6. Public community research

The Adobe After Effects community exposes separate Questions, Bug Reports, Feature Requests, and Announcements categories. These are useful for identifying recurring pain points and requested workflows.

Research method:
1. Search by subsystem and exact feature term.
2. Sample recent and older posts to avoid over-weighting one release.
3. Record version, OS/device, reproduction details, accepted workarounds, and Adobe response.
4. Cluster duplicates into root-cause or workflow themes.
5. Do not treat votes as a complete measure of demand.
6. Do not reproduce user-posted copyrighted media or private personal details.
7. Translate findings into Astra requirements only after technical validation.

## 7. Per-feature research template

### Feature: [official feature name]

- **Status:** Not researched / Researching / Researched / Specified / Implemented / Verified
- **Official references:**
- **Community references:**
- **Purpose and workflow:**
- **User-visible behavior:**
- **Parameters:** name, type, default, unit, range, precision, animatable, enum values.
- **Timing and interpolation:**
- **Coordinate/color/alpha semantics:**
- **Render order and dependencies:**
- **Edge cases and limitations:**
- **Astra UI behavior:**
- **Astra engine model:**
- **Implementation plan:** CPU/GPU/platform path.
- **Test plan and reference fixtures:**
- **Known differences:**
- **Confidence and open questions:**

## 8. FFX and AEP research

FFX presets and AEP projects are separate formats and must have separate parsers and research. Preserve raw records, sample provenance, hashes, unknown fields, and confidence levels. Do not assume a single container variant or infer undocumented fields from one file.

See [AEP/FFX Compatibility Research](aep-ffx-compatibility-research.md) for the dedicated format analysis, parser design, fixture matrix, security requirements, and compatibility tiers. This is the primary research document for these interchange formats.

## 9. Current research gaps

- Complete official feature inventory with current source links.
- Parameter-level research for every effect.
- Graph editor and keyframe interpolation semantics.
- Expression language and sandbox behavior.
- Mask/matte/render-order edge cases.
- Text animator and shape operator details.
- 3D renderer and supported import semantics.
- Tracking and rotoscoping workflows.
- Color management and HDR behavior.
- Render queue, codec and output module details.
- Current forum issue/feature-request clustering by subsystem.
- AEP format feasibility and supported interchange strategy.

Do not mark the master research complete until each feature entry has sources, implementation notes, and test requirements.


## 10. Media encoding and export research

### Primary platform references

- [Apple VideoToolbox](https://developer.apple.com/documentation/VideoToolbox) — platform hardware-accelerated encode/decode framework and compression/decompression sessions.
- [Apple VTCompressionSession](https://developer.apple.com/documentation/videotoolbox/vtcompressionsession-api-collection) — compression-session creation, frame submission, and completion workflow.
- [Apple VideoToolbox Compression Properties](https://developer.apple.com/documentation/videotoolbox/compression-properties) — codec/profile, bit depth, HDR metadata, alpha, and other compression properties. Individual encoders may not support every property.
- [Android MediaCodec](https://developer.android.com/reference/android/media/MediaCodec) — asynchronous codec operation, encoder configuration, profiles, and output-format validation.
- [Android Supported Media Formats](https://developer.android.com/media/platform/supported-formats) — platform format/container support and encoding/decoding distinctions.
- [Android MediaFormat](https://developer.android.com/reference/android/media/MediaFormat) — encoder profile/level configuration and related format keys.

### Evidence and implementation implications

- Apple documents VideoToolbox as the platform API for hardware-accelerated video encoding and decoding. A compression session is configured for a specific codec and dimensions; properties are set where supported, and frames are submitted with timestamps. Astra must handle session creation/configuration failures and unsupported properties rather than assuming universal encoder behavior.
- Android documents MediaCodec as an asynchronous codec API. Encoder configuration can be rejected based on profile, color format, width, height, frame rate, bitrate, and other constraints. Capability discovery and post-configuration validation are required.
- Android's supported-format documentation distinguishes encoder and decoder support. Astra must never expose an export codec based only on successful import/decode.
- Hardware acceleration is a capability of a particular codec implementation and configuration, not a guarantee attached to a codec name.
- Format support, bit depth, HDR, alpha, bitrate mode, and maximum frame rate must be tested as complete configurations on physical devices.

### Astra investigation matrix

| Area | Required investigation |
|---|---|
| Device ceilings | Per-model maximum output dimensions and validated combinations; iPhone product ceiling is UHD 4K, while iPad/Android ceilings are device-capability driven. |
| Frame rates | 24/25/30/50/60/120 FPS and other rates only where validated; separate composition, source, preview, and export frame rates. |
| Video codecs | H.264/AVC, HEVC, VP9, AV1, and conditional ProRes; encoder support must be independently verified. |
| Containers | MP4, MOV, WebM, with MKV as a conditional later target. |
| Audio | AAC and PCM baseline candidates; Opus/ALAC conditional on encoder and muxer support. |
| Quality | VBR/CBR/quality-based modes, target bitrate, profile/level, GOP interval, multipass where supported. |
| Color | SDR 8-bit baseline; 10-bit/HDR only with complete render-to-container support. |
| Reliability | Cancellation, encoder errors, thermal pressure, memory bounds, partial-file cleanup, retry, and output validation. |

### Research rules

- Do not infer support from file extension or codec name alone.
- Distinguish demuxer, decoder, encoder, and muxer support.
- Record device model, OS version, encoder name, hardware/software classification, codec/profile/level, input format, dimensions, frame rate, bitrate, rate-control mode, and result for every benchmark.
- Record both accepted configuration and actual output metadata. Some encoders may adjust or reject requested settings.
- Measure visual quality and throughput; maximum bitrate alone is not a quality metric.
- Use a representative test suite: low-motion, high-motion, fine detail, gradients, text/graphics, transparency, HDR where supported, and audio synchronization.
- Keep planned formats separate from formats verified on physical devices.
