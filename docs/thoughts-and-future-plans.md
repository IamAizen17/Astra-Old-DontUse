# Thoughts and Future Plans

This document is a parking lot for proposals and long-term possibilities. Items here are not commitments and must not be treated as implemented requirements until promoted into `TASK.md` and the relevant specification.

## Product direction

Astra should become a complete mobile-first professional compositing and motion-graphics tool. It should preserve the depth of a composition-based editor while adapting workflows to touch input and mobile resource constraints.

## Candidate future capabilities

- Desktop front ends sharing the same C++ engine and project format.
- Collaborative project review and comments.
- Cloud backup and optional project synchronization.
- Remote render queue for projects too large for mobile hardware.
- User-authored effect and tool SDK.
- Node-based compositing workspace.
- Procedural animation and reusable motion systems.
- Advanced 3D scene and camera tools.
- Multi-pass EXR workflows where platform and library support permit.
- Template and preset marketplace with license validation.
- Accessibility-focused editing modes and alternative gesture mappings.
- AI assistant that can inspect a composition and propose editable operations rather than flattening work into a video.

## Architecture questions to revisit

- Whether Slang or another shader authoring language offers a better long-term portable subset than GLSL + translation.
- Whether a node-based effect graph should be user-editable in addition to the internal render graph.
- Whether remote rendering should use the same serialized render graph and deterministic asset manifests.
- How to version and sandbox third-party effect plugins.
- How to support expression compatibility without executing arbitrary imported code.
- Which desktop platform and GPU backend should be first if desktop becomes a committed target.

## Non-goals until promoted

- Do not implement cloud services merely because they appear in this list.
- Do not add monetization, marketplace, collaboration, or telemetry without a product and privacy specification.
- Do not add a new graphics API or language without a measured engineering benefit.
- Do not claim desktop support before the build, UI, media, and GPU backends are validated.
