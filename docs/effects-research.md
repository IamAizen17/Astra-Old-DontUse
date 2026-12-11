# Effects Research and Implementation Catalogue

This is the source of truth for researching and implementing Astra effects. Each effect must have its own entry or linked specification. Do not invent parameter defaults or claim 1:1 behavior without evidence.

## 1. Effect implementation principles

- Preserve the documented effect name as a research alias where needed; Astra's public naming and branding remain original.
- Parameter names, types, defaults, units, ranges, grouping, and animation behavior must be researched individually.
- Keep manifest/schema, parameter evaluation, UI, and execution implementation separate.
- Support deterministic stack ordering and enable/disable/bypass.
- Support CPU, GPU, or hybrid execution according to measured requirements.
- One invalid effect package must not prevent other effects from loading.
- Validate package signature/checksum, manifest schema, shader variants, resource limits, and declared capabilities.
- Never execute arbitrary package code without an explicit, sandboxed extension model.
- Record backend-specific differences and fallback behavior.
- Effects that need history, multiple frames, neighborhood sampling, expanded bounds, or external assets must declare those dependencies.

## 2. Parameter schema

Initial parameter kinds:
- Float
- Integer
- Boolean
- Color
- Point / Vector
- Angle
- Enum
- Layer reference
- Group
- Curve / Gradient where required

Every parameter specification should include:
- Stable identifier.
- Display name and group.
- Type and dimensionality.
- Default value.
- Minimum, maximum, step, precision and units, where applicable.
- Enum identifiers and labels.
- Keyframe/animation support.
- Visibility/enabled conditions.
- Validation and migration behavior.
- UI control type.
- Serialization representation.

## 3. Effect execution contract

Each effect declares:
- Inputs and output semantics.
- Color space and bit-depth requirements.
- Alpha/premultiplication behavior.
- Pixel bounds and expansion requirements.
- Time dependency and frame-history requirements.
- CPU/GPU/hybrid implementation.
- Supported renderer backends and minimum capabilities.
- Intermediate formats and precision.
- Memory and performance estimates.
- Failure behavior and diagnostics.
- Version compatibility and migration.

## 4. Research priority groups

### Core image processing
Color correction, exposure, levels, curves, hue/saturation, tint, invert, channel operations, blur, sharpen, noise, grain, glow, vignette, distort, transform, displacement, warp, pixelate, posterize, threshold, edge detection.

### Keying and compositing
Keying, luma key, color key, spill suppression, matte cleanup, choke, feather, simple choker, matte operations, blend/compositing options.

### Stylization and generators
Gradient, ramp, fill, checkerboard, fractal/noise generation, pattern generation, grids, timecode, text/shape generators, stylization and halftone.

### Temporal effects
Echo, frame blending, trails, motion blur, time remapping, posterize time, temporal noise reduction and frame-history effects.

### Audio effects
Levels, EQ, filters, delay, reverb, modulation, dynamics and channel operations. Audio effects belong to the audio graph, not the image shader stack.

This is a research taxonomy, not a claim that every named effect has been implemented.

## 5. Per-effect research template

### [Effect name]

- **Research status:** Not researched / Researching / Researched / Specified / Implemented / Verified
- **Reference product/version:**
- **Official documentation:**
- **Community findings:**
- **Purpose and workflow:**
- **Parameter table:**

| Parameter | Type | Default | Range | Unit | Animatable | Notes |
|---|---|---|---|---|---|---|
| To be researched | | | | | | |

- **Input/output:**
- **Color space and alpha:**
- **Render order and bounds:**
- **Temporal behavior:**
- **Astra parameter schema:**
- **CPU/GPU implementation:**
- **Backend requirements:**
- **Performance/memory:**
- **Reference fixtures:**
- **Acceptance tests:**
- **Known differences and limitations:**

## 6. Verification levels

- **L0 Metadata:** Name and category discovered.
- **L1 Parameters:** Types, defaults, units, and ranges documented.
- **L2 Static behavior:** Static image behavior matches reference within stated tolerance.
- **L3 Animated behavior:** Keyframes, temporal behavior, and parameter interpolation validated.
- **L4 Backend parity:** All advertised GPU backends validated.
- **L5 Production:** Performance, memory, failure isolation, migration, and regression coverage pass.

An effect must not be advertised as equivalent at a higher level than the evidence supports.

## 7. Initial catalogue status

No effect has been researched and verified in this new repository yet. Populate entries from current official Adobe documentation and reproducible references. Start with foundational transforms, color correction, blur, glow, masks/mattes, keying, displacement, and temporal effects because they exercise distinct engine requirements.
