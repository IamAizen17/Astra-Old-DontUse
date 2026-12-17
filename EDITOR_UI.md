# Editor UI

## Reference fidelity requirement

The user supplied an original graphical editor design and requires a 1:1 implementation. Treat the image as the source of truth for layout, proportions, spacing, typography, icon placement, colors, timeline geometry and control arrangement. Do not redesign, reinterpret, simplify or add controls without approval.

The existing editor view is a temporary scaffold, not proof of pixel-level fidelity. Reinspect the original reference before changing visual geometry. If the image is unavailable in the active working context, request that it be reattached rather than guessing.

## Page structure

- `Pages/Home/`: home page and project entry points.
- `Pages/Editor/`: editor screen, preview, transport, timeline, ruler, layer rows, add-layer UI and editor-specific presentation.
- `Engine/`: C++ engine, C ABI, Swift bridge and renderer/media adapters.

The Editor page owns presentation and user interaction. It must not decode, render, encode or manipulate media directly.

## Fidelity acceptance

Compare an iPhone simulator screenshot against the supplied reference at the same aspect ratio. Validate safe areas, component bounds, alignment, spacing, text baselines, colors and timeline/preview proportions. Do not claim visual acceptance until this comparison is performed.
