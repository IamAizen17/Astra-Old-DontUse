# After Effects Official UI/Workflow Research Review

**Research date:** 2026-12-11  
**Source policy:** This review uses Adobe's official After Effects Help Center pages. It records documented AE behavior and derives Astra UI implications separately. It does not treat undocumented AEP binary structures as proven.

## Executive conclusion

Astra can safely begin implementation of the **UI shell and engine-independent navigation surfaces** after the user approves the visual direction. It is not yet safe to implement the complete editing UI as if all property, animation, effect, matte, and render semantics were finalized.

The current UI/UX specification has the right broad workspace coverage. Official Adobe documentation exposes several important workflow details that should be explicitly represented in Astra's UI contracts before the editing surfaces are frozen.

## Official Adobe findings and Astra implications

### 1. Properties are temporal; some are spatial

Adobe describes layer properties as temporal, and some (such as Position) as spatial as well. Transform is the basic property group; masks, effects, and 3D conversion add further groups. A stopwatch indicates whether a property can be animated. Adobe also documents reveal commands for modified properties and animated properties.

**Astra implication:**
- A property inspector must distinguish static value, animation-capable, animated, expression-driven, and currently selected keyframe states.
- Timeline property disclosure needs explicit "show animated" and "show modified" filters, not only expand/collapse.
- The model must distinguish temporal interpolation from spatial interpolation.
- The UI must not assume every animatable property has the same graph representation.

Source: [Adobe - Layer properties](https://helpx.adobe.com/after-effects/desktop/work-with-layers/layer-properties/layer-properties.html)

### 2. Temporal and spatial interpolation are different systems

Adobe's interpolation dialog distinguishes temporal interpolation (Linear, Bezier, Continuous Bezier, Auto Bezier, Hold) from spatial interpolation (Linear, Bezier, Continuous Bezier, Auto Bezier). Spatial keyframes additionally support roving and lock-to-time behavior.

**Astra implication:**
- Keyframe context actions need separate temporal and spatial interpolation sections.
- Roving is a spatial-keyframe timing behavior, not just another easing preset.
- The property schema must declare whether it has spatial dimensions.
- A single generic "easing" enum is insufficient for AE-compatible semantics.

Source: [Adobe - Keyframe interpolation](https://helpx.adobe.com/after-effects/desktop/animate-in-after-effects/animation-keyframes/keyframe-interpolation.html)

### 3. Graph Editor has property-dependent modes and dimension handling

Adobe documents value graph defaults for temporal properties and speed graph defaults for spatial properties. Curves can be shown individually or together; separate dimensions can split Position into X/Y/(Z) properties. Snapping targets include keyframes, current time, layer boundaries, markers, work-area boundaries, and composition boundaries.

**Astra implication:**
- Graph Editor must support value and speed modes with property-aware defaults.
- Multi-property graph display and per-dimension visibility need explicit UI.
- Separate dimensions is a semantic operation, not merely a visual toggle.
- Graph snapping should share the timeline's canonical time transform and snapping engine.
- The UI needs a clear indication of the active property, units, dimension, and graph mode.

Source: [Adobe - Animation basics and Graph Editor](https://helpx.adobe.com/after-effects/desktop/animate-in-after-effects/animation-basics/animation-basics.html)

### 4. Project items, footage items, and layers are not the same thing

Adobe states that imported source files become footage items; one source file can produce multiple footage items with different interpretation settings; one footage item can be used by multiple layers. Project panel ordering does not determine render order. Folder organization is a Project-panel concern. Missing footage can remain represented by placeholders, and proxies can be switched independently from the original footage.

**Astra implication:**
- Keep Project Assets/Footage, Compositions, and Composition Layers as distinct model/UI concepts.
- Do not treat a timeline layer as the source asset itself.
- Support multiple footage interpretations where the source model permits.
- Asset folder order must never be confused with composition layer stacking order.
- Missing footage should preserve its project identity and usages; relinking should restore all references to that footage item.
- Proxy state needs original/proxy identity, active-source state, and export policy.

Sources:
- [Adobe - Importing and interpreting footage](https://helpx.adobe.com/after-effects/desktop/work-with-footage-items/import-and-interpret-footage-items/importing-interpreting-footage-items.html)
- [Adobe - Footage items, missing footage, and proxies](https://helpx.adobe.com/after-effects/desktop/work-with-footage-items/manage-footage-items/footage-items.html)

### 5. Layer stacking order affects composition output

Adobe documents that layer numbering corresponds to stacking order, and stacking order affects rendering. Layer duration, start time, and stacking position are edited in the Timeline panel. Layer types include footage, cameras, lights, adjustment layers, nulls, solids, shapes, text, 3D layers, and precomposition layers.

**Astra implication:**
- Timeline layer order is semantic render order, not just list sorting.
- Reordering must update the composition model transactionally and trigger the correct render invalidation.
- Layer type is explicit and affects which property groups and contextual actions appear.
- The UI should distinguish source layer, synthetic layer, adjustment layer, camera/light, and precomposition layer.

Sources:
- [Adobe - Creating layers](https://helpx.adobe.com/after-effects/desktop/work-with-layers/create-layers/creating-layers.html)
- [Adobe - Layer properties](https://helpx.adobe.com/after-effects/desktop/work-with-layers/layer-properties/layer-properties.html)

### 6. Text animation is more than transforming a text layer

Adobe documents four distinct approaches: animate layer transforms, apply text animation presets, animate Source Text, or use text animators and selectors to affect individual characters or ranges. Text animators have animator properties and selectors; character-level 3D is a separate capability.

**Astra implication:**
- Text workspace needs distinct Source Text, typography, animator stack, and selector editing.
- Text preset application must be treated as a preset workflow, not a simple effect.
- Per-character 3D must not be conflated with ordinary layer 3D.
- Missing fonts and text layout differences need explicit import diagnostics.

Source: [Adobe - Animating text](https://helpx.adobe.com/after-effects/desktop/animating-text/text-animation/animating-text.html)

### 7. Properties panel provides contextual editing separate from timeline hierarchy

Adobe's current Properties panel offers contextual controls for text and shape layers, including transforms, text/paragraph settings, shape properties, and adding text animators. It is designed to expose common controls without navigating deeply through Timeline property hierarchies.

**Astra implication:**
- Keep a quick contextual inspector for common controls and a full property hierarchy for advanced editing.
- The quick inspector and timeline property tree must edit the same underlying properties.
- Contextual controls should change by layer type without hiding advanced properties from the full inspector.

Source: [Adobe - Properties panel](https://helpx.adobe.com/after-effects/desktop/animate-in-after-effects/animate-using-the-properties-panel/properties-panel.html)

### 8. Precomposition changes composition structure and has preservation options

Adobe's precompose workflow includes options that affect whether selected layer properties remain on the original layers or move into the new composition. Effects can also reference other layers as inputs.

**Astra implication:**
- Precompose must be a structured transaction with an explicit operation summary and preservation mode.
- Effects that accept layer inputs require dependency/reference UI; they cannot be modeled as only a flat list of scalar parameters.
- Composition nesting and layer-input references need cycle detection and missing-reference states.

Source: [Adobe - Precomposing, nesting, and pre-rendering](https://helpx.adobe.com/after-effects/desktop/work-with-compositions/precomposing-and-nesting/precomposing-nesting-pre-rendering.html)

### 9. Track mattes are relationships between layers

Adobe describes alpha and luminance mattes where one layer derives transparency from another layer's channels. Matte sources may be footage, graphics, text, or shapes.

**Astra implication:**
- A track matte is a layer-to-layer relationship, not a property group on the matte layer alone.
- UI must show the matte source, channel/mode, direction, and missing-source state.
- Matte references must survive layer reorder and import independently from visual row position.

Source: [Adobe - Track mattes and traveling mattes](https://helpx.adobe.com/after-effects/desktop/work-with-transparency-and-compositing/work-with-track-mattes-and-traveling-mattes/track-mattes-and-traveling-mattes.html)

### 10. Render Queue is a job system with multiple states and output modules

Adobe's Render Queue supports multiple render items, queued/unqueued/needs-output/failed/stopped/done states, output modules, estimated size/free space, elapsed/remaining time, logs, and post-render actions. It distinguishes the Render Queue from sending work to Adobe Media Encoder.

**Astra implication:**
- Render Queue should be a persistent job model, not a transient progress modal.
- A job may have one or more output targets/representations where supported.
- Status transitions, failure diagnostics, logs, destination validation, and output verification are first-class.
- Pause/resume/cancel behavior must be based on actual engine capabilities; do not copy AE's UI affordance unless Astra can honor it.
- Multi-format output can potentially reuse a rendered intermediate only if the engine contract proves that this is semantically correct.

Source: [Adobe - Basics of rendering and exporting](https://helpx.adobe.com/after-effects/desktop/render-and-export/basics-of-rendering-and-exporting/basics-rendering-exporting.html)

### 11. Color management is project-level and output-level

Adobe documents a working color space for compositing and output color management in render settings. The working space affects how footage is converted for compositing; bit depth influences the ability to preserve over-range values.

**Astra implication:**
- Composition/project color settings and export/output color settings must be separate but connected.
- Import inspection should record embedded profiles and interpretation decisions.
- UI must distinguish working space, display transform, and output transform rather than one generic "color profile" dropdown.
- HDR/over-range support must be capability- and pipeline-validated.

Source: [Adobe - Color management](https://helpx.adobe.com/after-effects/desktop/adjust-colors/color-management/color-management.html)

### 12. Workspaces are task-oriented and user-customizable

Adobe supports task-oriented workspaces, panel grouping, resizing, moving, floating, saving, resetting, and restoring custom arrangements.

**Astra implication:**
- Astra should offer named task layouts (for example, Edit, Animate, Effects, Text, Audio) with a limited mobile-appropriate set of panels.
- Tablet layouts can support resizable panels; phones should use focused workspaces/sheets rather than mimic floating desktop windows.
- Save per-device/window-class workspace state without changing project semantics.
- Provide a reliable reset-layout action.

Source: [Adobe - Workspaces, panels, and viewers](https://helpx.adobe.com/after-effects/desktop/get-started/get-familiar-with-the-interface/workspaces-panels-viewers.html)

### 13. Project portability includes dependencies and a collection report

Adobe's Collect Files workflow can collect all footage, footage used by all/selected/queued compositions, or only the project. The workflow produces a report describing files, effects, and fonts needed to recreate and render the project.

**Astra implication:**
- Project packaging should have explicit scopes: all assets, assets used by selected compositions, assets used by queued renders, or project-only.
- Produce a dependency manifest/report listing media, fonts, effects, plugins or other resources.
- The package operation must not silently omit missing or unsupported dependencies.

Source: [Adobe - Rendering/exporting and Collect Files](https://helpx.adobe.com/after-effects/desktop/render-and-export/basics-of-rendering-and-exporting/basics-rendering-exporting.html)

## Gaps to add to Astra's UI specification

The existing UI specification should be amended to explicitly include:

1. Timeline property filters: show animated, show modified, and property search.
2. Property state distinctions: static, keyframed, expression-driven, disabled, unsupported, opaque-preserved.
3. Separate temporal and spatial interpolation controls, including roving/lock-to-time for spatial keyframes.
4. Graph Editor value/speed modes, multi-property curves, separate dimensions, and full snapping target list.
5. Asset/footage identity separated from layer instances, including interpretation variants and proxy selection.
6. Layer-type taxonomy and type-specific inspector sections.
7. Text Source Text, animator stack, selector stack, presets, and per-character 3D distinctions.
8. Effect input-layer dependencies and references.
9. Precompose preservation choices and transactional preview.
10. Track matte source relationship and alpha/luma modes.
11. Persistent render-job states, output modules/targets, logs, disk-space information, and output validation.
12. Separate working/display/output color controls.
13. Task-oriented workspace presets and reset/restore behavior.
14. Project collection/package scopes and dependency report.

## UI implementation readiness decision

### Safe to implement after UI direction approval

- Navigation shell and responsive layout framework.
- Home and Projects browsing with local sample data.
- New Composition form and validation presentation, with capability values supplied by a future engine contract.
- Asset browser shell and import picker integration.
- Editor workspace layout, viewer frame, transport chrome, timeline visual shell.
- Inspector component framework and typed control renderers using schema-driven sample data.
- Graph Editor visual shell using deterministic sample curves.
- Effects browser and effect inspector shell driven by effect metadata.
- Import compatibility report UI driven by fixture JSON.
- Render Queue UI driven by explicit job-state models.
- Settings, accessibility, diagnostics and empty/error/loading states.

### Not safe to finalize or ship before engine contracts

- Real timeline edit operations and time calculations.
- Keyframe editing, temporal/spatial ease, graph evaluation and roving.
- Parent/child transforms, precompose and layer-input effect references.
- Mask/matte compositing semantics.
- Text animator and shape operator evaluation.
- Actual effect parameter behavior.
- AEP/FFX import/editability promises.
- Preview/render parity, cache invalidation, and export job guarantees.
- Color pipeline behavior and codec availability claims.

## Sources and verification notes

All sources above are Adobe Help Center pages. They are workflow/product documentation, not a binary AEP/FFX file-format specification. The page content should be rechecked when implementing a particular feature because Adobe Help content can change and some features vary by application version.

This review does not establish the internal AEP record layout, complete AE API semantics, or support for any Astra feature. Those require separate format research and engine contracts.

## Additional official UI/UX findings (11 December 2026)

The following research expands the prior Adobe feature inventory with interaction details and platform guidance. The source pages describe current product behavior and platform conventions; they do not establish AEP/FFX serialization or guarantee that Astra can reproduce every behavior.

### Adobe After Effects findings

1. **Contextual Properties panel:** selected-layer controls are surfaced beside the Composition viewer; text and shape layers expose additional controls; properties can be revealed in the Timeline. This supports a two-speed Astra inspector model. [Adobe Properties panel](https://helpx.adobe.com/after-effects/desktop/animate-in-after-effects/animate-using-the-properties-panel/properties-panel.html)
2. **Layer switches and shy behavior:** Timeline columns include layer switches and transfer controls; layer labels are available; shy layers can be hidden from the Timeline while remaining rendered. Astra must separate timeline filtering from output/render exclusion. [Adobe layer management](https://helpx.adobe.com/after-effects/desktop/work-with-layers/manage-layers/layers.html)
3. **Workspace persistence and viewer locking:** users can save/reset workspaces, stack/tab panels, resize groups, and lock viewers to a specific item. The ETLAT workflow allows editing one composition while monitoring another. Astra should adapt this as task presets and an explicit pinned-viewer mode, not blindly reproduce floating desktop panels. [Adobe workspaces and viewers](https://helpx.adobe.com/after-effects/desktop/get-started/get-familiar-with-the-interface/workspaces-panels-viewers.html)
4. **Guide system:** guides can be pixel- or percentage-based, pinned to edges, and individually color controlled. Percentage-based guides are especially relevant to mobile compositions with changing aspect ratios. [Adobe guide management](https://helpx.adobe.com/after-effects/desktop/view-and-preview/preview-video-and-audio/guide-creation-and-management.html)
5. **Preview configuration:** preview behavior has independent controls for video/audio, overlays, cache-before-playback, range, start position, frame rate, frame skip, resolution, and playhead behavior after stopping. Adobe documents RAM and disk cache markings and interactive update trade-offs. Astra's preview UI should be a profile/configuration model, not a single quality slider. [Adobe previewing](https://helpx.adobe.com/after-effects/desktop/view-and-preview/preview-video-and-audio/previewing.html)
6. **Keyboard shortcut editor:** Adobe provides a visual shortcut editor and customizable mappings. Astra should have searchable commands, shortcut conflict handling, platform-aware defaults, and reset behavior. [Adobe keyboard shortcuts](https://helpx.adobe.com/after-effects/desktop/get-started/keyboard-shortcuts/keyboard-shortcuts-reference.html)

### Apple platform UX findings

7. **iPad multi-input:** iPad users combine Multi-Touch, keyboard, trackpad/pointing devices, Apple Pencil, and voice. Large displays should expose more useful content and resizable panels rather than merely enlarge phone controls. [Apple Designing for iPadOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-ipados)
8. **Gesture conventions:** familiar gestures should retain familiar meanings; custom gestures should be discoverable and supplementary, not the only path to important actions. Locked/unavailable interactions should communicate why they cannot proceed. [Apple Gestures](https://developer.apple.com/design/human-interface-guidelines/gestures)
9. **Pointer selection and drag/drop:** iPad pointer input supports productivity workflows; custom views may need explicit band-selection behavior. Pointer input complements rather than replaces touch. [Apple Pointing Devices](https://developer.apple.com/design/human-interface-guidelines/pointing-devices)
10. **Multitasking and context restoration:** iPad users can use windowed and split contexts. Apps should save and restore their state, and user-initiated work that can finish without input should be designed for background completion where platform APIs allow. [Apple Multitasking](https://developer.apple.com/design/human-interface-guidelines/multitasking)
11. **Accessibility target sizing:** Apple's guidance lists 44 × 44 pt as the default iOS/iPadOS control size and 28 × 28 pt as the minimum. Astra should target the default for frequent controls, with enlarged hit regions and precision alternatives for dense editing controls. [Apple Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)

### Consequences for Astra

- The editor should expose Quick Properties and a full property Timeline as coordinated views.
- Timeline rows need explicit switches, labels, filters, and semantic separation of shy/hidden/render-disabled states.
- Workspace presets, saved layout state, reset, and safe layout migration are now required planning items.
- Viewer guides, overlays, and preview profiles need their own state models and must not be confused with rendered composition content.
- Preview configuration and cache feedback need more detail than Auto/Full/1/2/1/4/1/8 resolution choices.
- Tablet acceptance must cover keyboard, pointer, Pencil, multitasking, drag/drop, and resizable windows.
- Essential operations must have visible/accessibility/keyboard alternatives to custom gestures.
- Touch target sizing, scalable text, focus order, and non-color status cues are acceptance criteria, not visual polish.

### Source limits and verification

Adobe pages are current product documentation and may change as the product evolves. Apple HIG pages define platform design guidance rather than Astra implementation APIs. No source in this review proves that a specific feature is implemented in Astra or that the corresponding AEP/FFX records have been decoded. These findings therefore update the UI specification and review gates only.
