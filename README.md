# Astra Video Editor

Astra is a mobile-first, professional motion-graphics, compositing, animation, and video-editing application. Its product ambition is broad functional parity with the workflows and capabilities of Adobe After Effects, redesigned for touch-first iPhone, iPad, and Android devices.

Astra is an independent implementation. We study public documentation, publicly accessible community discussions, observable workflows, and user needs. We implement original code, original assets, and our own mobile interaction model. Functional parity does not authorize copying Adobe source code, proprietary assets, trademarks, or protected artwork.

> **Project status:** Initial modular Compose UI and mobile build workflows are committed. Android common tests, debug/release APK builds and APK signature checks pass on the latest validation run. iOS currently requires Xcode 26 / iOS 26 SDK because Compose Multiplatform 1.11.1 references an iOS 26 UIKit symbol; the validation and release workflows explicitly select that toolchain. The native editing/rendering engine and project persistence are not implemented; a feature is not implemented merely because it appears in the specification.

## Product goals

- Professional composition-based editing, not only a conventional clip timeline.
- Multi-layer compositing, nested compositions, precompositions, masks, mattes, shapes, text, 3D scenes, effects, animation, audio, and export.
- A touch-first interface with a professional timeline, property inspector, effect stack, graph editor, dedicated all-projects browser, and contextual editing controls.
- A high-quality mobile export target up to UHD 4K (3840 × 2160) and 120 FPS, subject to device-specific encoder capability. iPhone output is capped at UHD 4K; iPad and Android limits are detected per device.
- Broad, capability-gated video/audio codec and container support, with custom bitrate/quality controls and a managed render queue.
- Responsive preview and predictable export on supported mobile hardware.
- A modular native engine that can later support desktop front ends without rewriting project semantics.

## Technology baseline

| Area | Decision |
|---|---|
| Native engine | C++20 |
| Native build | CMake + Ninja |
| Shared application UI | Kotlin + Compose Multiplatform |
| Apple GPU | Metal |
| Android GPU | Vulkan preferred, OpenGL ES fallback |
| Shader authoring | Defined portable GLSL subset; backend-specific compilation and validation |
| Apple media | VideoToolbox, Core Audio / AVAudioEngine adapters, Core ML where appropriate |
| Android media | MediaCodec, Oboe, NNAPI where appropriate |
| AI inference | GPU/accelerator first, validated CPU/XNNPACK fallback, adaptive AI capability tiers |
| Persistence | SQLite + versioned project package |
| Project package | `.astraproject` (proposed; do not assume compatibility until format is implemented) |
| Effect package | `.astraeffect` (proposed; versioned schema) |
| Model package | `.astramodel` (proposed; signed/verified manifest and weights) |

Development follows a planning-first sequence: [AEP/FFX compatibility research](docs/aep-ffx-compatibility-research.md) and broader [AE feature research](docs/research.md), then complete [UI/UX planning](docs/design.md), then [engine specifications](docs/architecture.md) and platform implementation readiness. See the [Pre-Implementation Plan](docs/pre-implementation-plan.md) for the gates. Engine implementation is intentionally deferred until the research and design are reviewed.

## Platform targets

- iOS/iPadOS 16.0 minimum.
- Android 9 / API 28 minimum.
- 64-bit devices are the initial target. Confirm OS ABI and actual device support rather than inferring it from the processor.
- Desktop is a future target. Keep core project, timeline, effect, and render-graph semantics platform-independent.

## Repository map

- `AGENT.md`: mandatory contributor and AI-agent operating contract.
- `TASK.md`: durable task queue, milestones, acceptance criteria, and verified status.
- `docs/architecture.md`: system architecture and module boundaries.
- `docs/design.md`: product, workspace, and interaction specification.
- `docs/research.md`: After Effects workflow and feature research index.
- `docs/aep-ffx-compatibility-research.md`: AEP/AEPX/FFX format research, parser architecture, sample fixture plan, and compatibility tiers.
- `docs/pre-implementation-plan.md`: planning-first sequence, AE behavior comparison, UI/engine contracts, and implementation gates.
- `docs/effects-research.md`: effect catalogue and per-effect implementation research.
- `docs/ai-research.md`: AI capabilities, models, runtimes, and safety/performance research.
- `docs/rendering-reuse.md`: audit and migration plan for reusable Aether Rendering work.
- `docs/bugs-and-limitations.md`: active defects, limitations, root causes, fixes, and regression tests.
- `docs/references/README.md`: primary sources, community research, and reference provenance.
- `docs/thoughts-and-future-plans.md`: proposals and deferred ideas, clearly separated from commitments.
- `docs/ui-module-architecture.md`: Compose module boundaries, state ownership, extension rules, and current implementation scope.

## Mobile release workflow

The manually triggered [Mobile Release workflow](.github/workflows/mobile-release.yml) builds a signed Android APK and an unsigned iOS IPA, verifies/package-checks each artifact, creates one combined ZIP and SHA-256 checksums, and publishes both platforms in one GitHub Release. Android signing requires the four documented keystore secrets. The iOS build requires no Apple signing credentials; the resulting IPA must be signed later before installation. The separate [Mobile Build Validation workflow](.github/workflows/mobile-ci.yml) runs on pushes to main and pull requests. First clean-run verification is pending. See [Release Workflows](docs/release-workflows.md).

## Development

Gradle is provisioned in CI at version 8.13 with Java 17. The repository does not currently check in a Gradle wrapper. For Android validation, run `gradle :composeApp:testDebugUnitTest :androidApp:assembleDebug`. The iOS project is generated with XcodeGen from `iosApp/project.yml`; use the commands in the mobile CI workflow. These commands are configured but remain unverified until the first clean CI jobs pass.

Expected native build direction:

```sh
cmake -S engine -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug
cmake --build build
ctest --test-dir build --output-on-failure
```

These commands are a target convention, not a claim that the build system currently exists.

## Project rules

1. Read `AGENT.md` and `TASK.md` before making changes.
2. Inspect the actual repository and build configuration before coding.
3. Keep planned, implemented, and verified states distinct.
4. Preserve user work and never overwrite unrelated changes.
5. Every bug fix requires a root-cause explanation and regression coverage where practical.
6. Update the task ledger and relevant documentation with each meaningful change.
7. Do not claim performance, parity, compatibility, or test success without evidence.

## Product references

Start with [Adobe's After Effects user guide](https://helpx.adobe.com/after-effects/desktop.html), [After Effects community](https://community.adobe.com/after-effects-526), and the curated [reference index](docs/references/README.md).


### Resolution and export targets

Astra's planned upper target is UHD 4K (3840 × 2160) at up to 120 FPS where the selected device and encoder support the complete configuration. iPhone output is capped at UHD 4K; iPad and Android limits are determined from runtime device capabilities. Codec availability, bitrate modes, profiles, and frame rates are validated per encoder. These are product targets, not verified support claims. See [Design](docs/design.md#14-resolution-frame-rate-media-encoding-and-export-experience), [Architecture](docs/architecture.md#14-export-capability-negotiation-and-encoding), and [Research](docs/research.md#10-media-encoding-and-export-research).
