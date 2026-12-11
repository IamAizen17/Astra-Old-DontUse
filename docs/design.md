# Astra Product and Interaction Design

**Status:** Product direction and initial interaction requirements. Visual tokens and screen specifications must be refined against actual device prototypes.

## 1. Product experience

Astra is a touch-first professional motion-graphics and compositing editor. It should expose the depth of a desktop composition application without forcing desktop panel density onto a phone.

The editing model is composition-first and layer-based. A conventional clip editor is insufficient.

Design principles:
- Professional control without clutter.
- Preview and timeline remain central.
- Contextual tools reveal complexity progressively.
- Every operation is precise, reversible, and discoverable.
- Phone and tablet layouts share semantics but not necessarily identical panel geometry.
- Landscape is a first-class editing orientation; portrait remains usable for browsing and focused tasks.
- Dark, low-distraction visual system with clear hierarchy and restrained accent colors.

## 2. Main navigation and workspaces

Planned destinations:
- Home and project browser.
- Editor / composition workspace.
- Effects browser and effect inspector.
- Graph editor and animation workspace.
- Media and asset manager.
- Text and typography workspace.
- Shape/vector workspace.
- Masks, tracking and rotoscoping workspace.
- 3D scene workspace.
- Audio workspace.
- AI tools and model manager.
- Render queue and export settings.
- Preferences, storage, diagnostics and help.

## 3. Editor workspace

Core regions:
1. Project/composition header with navigation, project title, undo/redo, save state, workspace actions and render/export.
2. Composition viewer with frame, pasteboard, guides, selection bounds, transform handles, overlays and preview quality.
3. Transport/time controls with play/pause, frame stepping, time display, marker/keyframe navigation.
4. Timeline with ruler, playhead, layers, clips, properties, keyframes, markers and work area.
5. Contextual tool dock and selected-layer/property inspector.

The layout must adapt. Do not shrink the preview or timeline below usable sizes simply to preserve a fixed panel ratio.

## 4. Timeline design requirements

The timeline must support:
- Multiple layer types, nested compositions and deep layer stacks.
- Independent layer duration, in/out points, source offsets and time remapping.
- Frame-accurate move, trim, slip, split, stretch, reorder, duplicate, precompose and delete.
- Layer switches: visibility, solo, lock, shy, guide, motion blur, 3D, audio, label, parenting and matte selection where applicable.
- Keyframe tracks and property expansion.
- Graph editor entry for animated properties.
- Markers, work area, snapping and selection.
- Audio waveforms and automation.
- Undo/redo and non-destructive editing.
- Multi-select by clear gesture and accessible alternative.
- Compact, expanded and full-screen timeline modes.

The timeline coordinate transform must be a single shared model for ruler, playhead, layer lanes, clips, keyframes, cache indicators, and graph editor. Independent per-component scale/offset calculations are prohibited because they create alignment drift.

## 5. Graph editor and animation design

Support separate value and speed graph modes, property selection, keyframe selection, spatial paths, temporal easing, Bezier handles, hold/linear/Bezier interpolation, snapping, numeric precision, and keyframe navigation.

- Display units and axes appropriate to the selected property.
- Distinguish spatial dimensions from temporal speed/value curves.
- Handle one-dimensional and multidimensional properties.
- Expose interpolation controls per keyframe.
- Make handle manipulation predictable on touch with magnification/precision mode.
- Keep graph data in the engine; UI is an editor/visualization of that model.
- Support undoable graph edits and deterministic frame evaluation.

## 6. Layer and property inspector

A selected layer exposes:
- Name, type, source, duration and switches.
- Transform: anchor, position, scale, orientation/rotation, opacity.
- Layer-specific properties.
- Masks, mattes, blending and parenting.
- Effects stack and parameter groups.
- Keyframe controls and graph access.
- Reset, copy/paste, duplicate, precompose, replace source and delete.

Do not show irrelevant controls for a layer type. Every parameter control must display units, valid range, animation status, and direct numeric editing where practical.

## 7. Effects workflow

- Searchable, categorized effect browser.
- Effect stack with deterministic render order.
- Independent enable/disable and bypass.
- Parameter inspector with typed controls and grouped parameters.
- Keyframe affordance for animatable parameters.
- Presets and reusable effect configurations.
- Effect package diagnostics and compatibility display.
- Adjustment layers affect eligible layers below according to composition order.
- A failing effect must not prevent unrelated effects from loading or running.

## 8. Text, shapes, masks and 3D

### Text
Typography controls, font selection, character/paragraph layout, fill/stroke, tracking/leading, text animators, path text, source text animation, and font fallback.

### Shapes
Vector paths, groups, fills, strokes, gradients, trim paths, path operators, repeaters, transforms and shape-level animation.

### Masks and mattes
Editable paths, add/subtract/intersect modes, feather, expansion, opacity, inversion, animated paths, tracking, alpha/luma mattes and clear diagnostics for unsupported modes.

### 3D
3D layer transforms, camera, lights, depth, material controls, coordinate gizmos, scene navigation and explicit capability tiers. Do not label a 2.5D implementation as full 3D.

## 9. Preview and interaction

- Pinch zoom and pan in viewer; reset/fit controls.
- Distinguish viewer navigation gestures from layer manipulation.
- Preview resolution and playback quality controls.
- Show stale/rendering states without blocking interaction.
- Never substitute a raw source frame for a missing composite except in an explicit source-isolation mode.
- Use haptics sparingly for snapping, keyframe insertion, and discrete state changes.
- Support keyboard, pointer, VoiceOver/TalkBack and large text.

## 10. Phone and tablet adaptation

Phone:
- Progressive disclosure and focused workspaces.
- Timeline can expand to full screen.
- Contextual inspectors rather than permanently visible multi-column panels.
- Precision editing mode for numeric and graph work.

Tablet:
- Persistent viewer/timeline split where space allows.
- Multi-panel layouts and draggable dividers.
- Optional floating inspectors and tool palettes.
- Keyboard and pointer support.

## 11. Design acceptance criteria

A screen is not complete because it looks correct in a static mockup. Verify:
- Real controls are connected to engine operations.
- Layout at supported smallest and largest screen sizes.
- Portrait and landscape.
- Safe areas and keyboard behavior.
- Touch conflicts, cancellation and undo.
- Accessibility labels and focus order.
- Long names, many layers, large values, empty states and errors.
- No placeholder or decorative control presented as functional.
