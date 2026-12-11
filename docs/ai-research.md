# AI Research and Runtime Strategy

**Status:** Architecture direction proposed; model-by-model selection and device benchmarks remain open.

## 1. Product goals

AI should extend professional editing workflows without becoming a requirement for ordinary editing. Core project editing, timeline, rendering, and export must work offline without cloud inference.

Research and implementation targets:
- Object/person segmentation and matte generation.
- Rotoscoping assistance and matte refinement.
- Object tracking and point tracking.
- Object removal and content-aware reconstruction.
- Background removal and subject isolation.
- Upscaling and restoration.
- Denoising and frame interpolation.
- Speech transcription, captions and audio assistance.
- Semantic media search and asset organization.
- Prompt-assisted composition/effect setup.
- Generative image/video features only where model licensing, device capability, and product scope permit.

These are candidate capabilities, not shipped features.

## 2. Runtime architecture

- ONNX Runtime is the primary inference abstraction.
- Negotiate execution providers at runtime.
- Apple: evaluate Core ML execution provider and native Core ML model paths.
- Android: evaluate NNAPI and CPU/XNNPACK execution paths.
- Keep a CPU fallback for supported models.
- Do not assume all operators, tensor types, quantization modes, or dynamic shapes are supported by every provider.
- Benchmark each provider/model/device combination and cache validated capability decisions.
- Separate inference scheduling from the real-time audio callback and UI thread.

## 3. Model package

Proposed `.astramodel` package includes:
- Versioned manifest.
- Model files and tokenizer/configuration assets.
- SHA-256 or stronger integrity hashes.
- Model family, task, input/output tensor specifications.
- Runtime and operator requirements.
- Quantization format and numerical precision.
- Supported execution providers and minimum hardware requirements.
- Estimated RAM/VRAM and working-set budget.
- License identifier and attribution.
- Model provenance and source URL.
- Version, compatibility, and rollback metadata.

Package installation must validate manifest, hashes, file paths, size limits, license metadata, and compatibility. Model files are untrusted input.

## 4. Adaptive device policy

At runtime evaluate:
- OS and ABI.
- CPU features and core topology.
- GPU API/features and available memory.
- RAM budget and memory pressure.
- Thermal state.
- Provider availability and operator coverage.
- Model quantization and input resolution.
- Measured latency and peak memory.

Choose the fastest compatible provider that meets stability and quality constraints. If acceleration fails or becomes unavailable, fall back safely. Do not assume a GPU or neural accelerator is faster for every model.

## 5. Mobile device baselines

Initial reference devices:
- Infinix Hot 10 Play: 4 GB RAM, Helio G25 / PowerVR GE8320. Low-end memory/performance baseline; verify Android version and ABI on the actual unit.
- Infinix Note 8i: Helio G80 / Mali-G52 MC2.
- Samsung Galaxy S8: Snapdragon 835 / Adreno 540.
- iPhone 11: A13, 4 GB RAM.

Do not infer exact provider or API availability from the chipset alone. Collect device reports and runtime capability data.

## 6. Memory and scheduling

- Load models on demand.
- Enforce per-model and global memory budgets.
- Evict inactive models and intermediate tensors.
- Use quantized variants where quality is acceptable.
- Use tiling/chunking for large images where supported.
- Cancel obsolete requests.
- Keep inference off real-time audio and UI-critical threads.
- Prioritize interactive requests over background indexing.
- Respect thermal and battery constraints.
- Persist only regeneratable results in caches; do not make project correctness depend on an inference cache.

## 7. Privacy and safety

- Prefer on-device inference for user media.
- Cloud inference is optional, clearly disclosed, and opt-in where user content leaves the device.
- Do not upload user media without explicit authorization.
- Define retention, deletion, and telemetry policy before cloud features ship.
- Validate model outputs and enforce dimensions/resource limits.
- Do not execute arbitrary code bundled with model packages.
- Record model license and allowed use before distribution.

## 8. Research template per model/feature

- **Feature/task:**
- **Model name/version:**
- **Source and license:**
- **Model format:**
- **Input/output tensor shapes:**
- **Operators and opset:**
- **Quantization:**
- **Providers tested:**
- **Target devices:**
- **Latency median/P95:**
- **Peak RAM/VRAM:**
- **Quality metric/reference:**
- **Failure cases:**
- **Offline behavior:**
- **Privacy implications:**
- **Acceptance criteria:**

## 9. Initial research backlog

1. Segmentation model for rotoscoping and object matte.
2. Optical-flow/tracking model for motion assistance.
3. Inpainting model for object removal.
4. Super-resolution model for footage enhancement.
5. Denoising model for image/video.
6. Speech recognition for captions and transcript search.
7. Lightweight on-device semantic media embedding.
8. Generative capabilities and licensing assessment.

No model is approved for distribution until its license, provenance, device performance, and output quality are reviewed.
