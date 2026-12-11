# Testing and Performance Validation

## 1. Test layers

- Unit: timebase, frame conversion, property evaluation, interpolation, project models, effect parameter validation.
- Integration: project persistence, composition evaluation, media import/decode, render graph, audio graph, export.
- Golden image: deterministic frame output for representative compositions and effects.
- Backend conformance: Metal, Vulkan, and Android OpenGL ES fallback.
- Fuzz: project/package parsers, effect manifests, model manifests, media metadata, binary interchange parsers.
- Stress: many layers, long compositions, large media, cache churn, cancellation, memory pressure, background/foreground.
- Device: physical phones and tablets for performance, thermals, memory and lifecycle.
- UI: gestures, accessibility, keyboard, safe areas, orientation, large text and long sessions.

## 2. Benchmark protocol

Every benchmark report includes:
- Device model, chipset, RAM, OS, ABI, GPU/API and app build.
- Composition fixture and media properties.
- Output resolution, frame rate, bit depth, color space and preview quality.
- Cold or warm cache state.
- Run count, warmup count and duration.
- Median and P95 frame time/latency.
- Dropped frames, decode time, GPU time, CPU time and export throughput where measurable.
- Peak app RAM, GPU memory estimate and cache sizes.
- Battery/thermal state and throttling observations.
- Known background activity and test conditions.

Do not compare numbers collected under materially different conditions.

## 3. Initial device matrix

| Device | Hardware | Role |
|---|---|---|
| Infinix Hot 10 Play | Helio G25, PowerVR GE8320, 4 GB RAM | Low-end baseline |
| Infinix Note 8i | Helio G80, Mali-G52 MC2 | Mid-tier Android |
| Samsung Galaxy S8 | Snapdragon 835, Adreno 540, 4 GB RAM | Older flagship GPU |
| iPhone 11 | A13, 4 GB RAM | Apple baseline |

Confirm actual OS version, ABI, driver, graphics API and codec capabilities on the physical device. Hardware names alone do not prove feature availability.

## 4. Performance targets

Targets are hypotheses until measured. Establish separate targets for UI responsiveness, preview playback, scrubbing, export throughput, memory, and thermal stability.

Do not use one synthetic frame rate as proof that all compositions run at that rate. Define representative workloads: single clip, multi-layer, effects-heavy, text/shape, nested comps, temporal effects, audio mix, and AI-assisted work.

## 5. Regression fixture policy

- Store only fixtures that can legally be redistributed.
- Record provenance, license, hash, expected output, and generating tool/version.
- Avoid embedding private user projects or media.
- Use deterministic procedural fixtures when possible.
- Keep baseline outputs versioned and review intentional changes.
