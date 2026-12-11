# Aether Rendering Reuse and Migration Audit

This document determines what can be reused from the user's earlier Aether Rendering work and the Aether_Editor rendering implementation.

**Status:** Audit pending. No source code has been copied into Astra and no component is approved for reuse until its actual source, license, dependencies, and tests have been inspected.

## 1. Source projects to inspect

### Aether Rendering

The user identified a separate Aether Rendering project. Its exact GitHub repository identity/source location was not found in the accessible repository inventory during documentation setup. The name may refer to a project, local workspace, or repository under a different name.

Required before audit:
- Confirm exact repository URL or local source location.
- Confirm read/write access and active branch/commit.
- Inspect full directory tree and build configuration.
- Record licenses for source and dependencies.
- Identify test suites, sample assets, and known-good commits.
- Do not infer source paths or claim that code was inspected until access is established.

### Aether_Editor

Known repository: [IamAizen17/Aether_Editor](https://github.com/IamAizen17/Aether_Editor). Its existing implementation is Swift/SwiftUI and has a rendering subsystem. The repository contains prior work on composition preview, frame scheduling/cache, media decode, effects, timeline, and project persistence. The actual current source files and commit must be inspected before selecting code.

## 2. What should be evaluated for reuse

| System | Reuse question | Likely Astra treatment |
|---|---|---|
| Composition evaluation | Are semantics independent of Swift/Apple APIs? | Port domain logic or rewrite |
| Frame/timebase math | Is it deterministic and tested? | Reuse algorithms after tests |
| Render graph | Are nodes/resources backend-independent? | Preserve graph model; port backend |
| Frame scheduler | Does it handle cancellation/stale frames/deadlines? | Reuse algorithm after stress tests |
| Frame cache | Are keys complete and memory bounded? | Reuse design/algorithms; adapt storage |
| Texture pool | Is it tied to Metal/Swift types? | Rewrite backend resource management |
| Media decode | Does it use AVFoundation-only objects? | Reimplement adapters for VideoToolbox/MediaCodec |
| Compositor | Is it CPU/Metal-specific or separable? | Port semantics; rewrite GPU implementation |
| Effects ABI | Is schema/versioning robust and language-neutral? | Preserve schema concepts; redesign C++ package ABI |
| Shader code | Is it portable GLSL or backend-specific? | Reuse shaders only after license/semantic review |
| Audio | Is DSP logic independent of AVAudioEngine? | Port DSP algorithms; rewrite platform output |
| Export | Is render evaluation shared with preview? | Preserve semantics; rewrite encoders/adapters |
| Proxy/cache storage | Is the format stable and portable? | Reuse formats only after validation |
| Tests/fixtures | Are they redistributable and deterministic? | Reuse tests/fixtures where permitted |

## 3. Known rendering concepts worth preserving

The prior Aether engineering work identified these important behaviors. Treat them as candidate requirements, not proof that each implementation is currently correct:

- Composition-level frame rendering rather than displaying a selected source clip as the final preview.
- Multiple overlapping video/image/shape/text layers.
- Deterministic frame-based time evaluation.
- One shared timeline transform for ruler, lanes, markers, playhead, keyframes and cache strip.
- Bounded frame request pump, newest-pending replacement, cancellation and stale-result rejection.
- NV12 decode path and reusable decode sessions where supported.
- Proxy generation for high-resolution/high-bitrate media, while export uses original media.
- Texture/pixel-buffer pooling and bounded decoded-frame cache.
- Dependency-aware render invalidation.
- Preview quality adaptation under measured frame-time and memory pressure.
- No raw-source fallback during normal composite playback; isolation must be explicit.
- Preview/export composition semantics must remain aligned.
- Per-effect failure isolation.
- Render order and layer/matte/adjustment/precomposition semantics must be explicit.

## 4. Audit procedure

For every candidate component:

1. Record source repository, commit, file paths, language, dependencies and license.
2. Read implementation and all call sites.
3. Identify platform-specific types and hidden lifecycle assumptions.
4. Inspect tests and run them if the source environment is available.
5. Check memory ownership, threading, cancellation, stale state, error paths and performance.
6. Classify the component:
   - **Reuse:** portable, tested, compatible, and license-cleared.
   - **Port:** sound algorithm but platform/language-specific implementation.
   - **Rewrite:** unsafe, tightly coupled, untested, incompatible, or based on obsolete assumptions.
   - **Reference only:** useful design knowledge but not reusable code.
   - **Reject:** license, security, correctness, or maintenance risk.
7. Create an Astra interface and migration plan.
8. Port in small units with tests before replacing the existing path.
9. Compare behavior against original tests/fixtures.
10. Record the decision and evidence below.

## 5. Component audit register

| Component | Source path / commit | License checked | Tests reviewed | Decision | Astra target | Status |
|---|---|---|---|---|---|---|
| Render graph | Pending | No | No | Pending | C++20 RHI/render graph | Not audited |
| Composition evaluator | Pending | No | No | Pending | C++20 Composition | Not audited |
| Frame scheduler | Pending | No | No | Pending | C++20 scheduler | Not audited |
| Frame cache | Pending | No | No | Pending | C++20 cache | Not audited |
| Media decode | Pending | No | No | Pending | Platform media adapters | Not audited |
| Compositor | Pending | No | No | Pending | C++20 compositor + GPU backends | Not audited |
| Effect system | Pending | No | No | Pending | C++20 effect runtime | Not audited |
| Audio | Pending | No | No | Pending | C++20 DSP + platform output | Not audited |
| Export | Pending | No | No | Pending | C++20 export pipeline | Not audited |
| Tests/fixtures | Pending | No | No | Pending | Astra test suite | Not audited |

## 6. Porting constraints

- Astra uses C++20 as its only native engine language. Do not retain Rust as an engine dependency.
- Swift/SwiftUI rendering code is not directly portable to C++. Separate algorithms from platform APIs.
- Metal code may be retained only as an Apple backend implementation with a documented C++/Objective-C++ boundary.
- Android requires its own Vulkan/OpenGL ES and MediaCodec adapters.
- Preserve proven algorithms, not accidental implementation details.
- Do not copy a dependency or sample asset without license review.
- Keep old and new paths isolated during migration so regressions can be compared.
- Benchmark before and after porting on the same device and workload.

## 7. Required audit deliverables

- Exact source repository and commit identifiers.
- Full rendering architecture map.
- File-by-file component inventory.
- Dependency and license report.
- Test/benchmark evidence.
- Reuse/port/rewrite/reject decision per component.
- Astra target module and interface.
- Migration order and regression plan.
- Confirmed known bugs and limitations transferred to `docs/bugs-and-limitations.md`.

## 8. Audit log

No code-level audit has been completed yet. Update this section only after inspecting the source repositories and running available tests.
