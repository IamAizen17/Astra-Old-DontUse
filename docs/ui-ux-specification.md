# Astra UI/UX Specification

**Status:** Draft for product review. This is a planning artifact, not an implementation claim. AEP/FFX-dependent controls remain conditional until Phase A research confirms their semantics. Do not implement UI controls for behavior that has not been specified by research and engine contracts.

## 1. Product definition

Astra is a mobile-first, composition-based motion graphics and compositing editor for creators who need layered video, animation, effects, typography, shapes, audio, and export on phones and tablets.

The interface should deliver professional editing depth without copying Adobe's desktop panel layout. After Effects is the behavioral reference; Astra uses an original touch-first information architecture and visual identity.

### Product principles

1. Composition and layer semantics are primary. Astra is not a clip-only editor.
2. Viewer and timeline are the central workspace.
3. Common actions are immediate; advanced operations use contextual inspectors or focused workspaces.
4. Every edit is precise, reversible, frame-aware, and discoverable.
5. UI availability reflects actual engine and device capability.
6. Import never silently discards unsupported project data.
7. Phone and tablet share concepts and commands, not necessarily identical panel geometry.
8. The interface remains useful offline for local project work.
9. Accessibility and keyboard/pointer operation are product requirements, not later polish.
10. Do not display inert controls or claim unsupported behavior.

## 2. Navigation architecture

### Main destinations

- **Home:** Overview and Projects.
- **Assets:** project media and reusable resources.
- **Settings:** application, editor, performance, storage, and support preferences.
- **Editor:** focused workspace opened for a project/composition; not a permanent bottom-navigation destination.

Phone uses bottom navigation for Home, Assets, and Settings. Tablet may use a navigation rail or compact sidebar. New Composition is a prominent Home action, not a navigation destination.

### Navigation map

```text
App
├── Home
│   ├── Overview
│   ├── Projects
│   ├── Project actions
│   └── New Composition
├── Assets
│   ├── Project Media
│   ├── Effects Library
│   ├── AI Models
│   └── Plugins
├── Settings
│   ├── General / Accessibility
│   ├── Editor
│   ├── Performance / AI
│   ├── Media & Import
│   ├── Export & Rendering
│   ├── Storage
│   └── About / Diagnostics
└── Editor
    ├── Composition Viewer
    ├── Timeline
    ├── Layer / Property Inspector
    ├── Effects Browser / Effect Inspector
    ├── Graph Editor
    ├── Text / Shape / Mask workspaces
    ├── Audio workspace
    ├── Import / Compatibility Report
    ├── Export Settings
    └── Render Queue / History
```

Navigation must preserve unsaved state and restore project, composition, selection, current time, timeline zoom/scroll, and open inspector when returning from a focused sub-workspace.

## 3. Screen inventory

Each screen has one primary job. Subscreens may be sheets or focused modes on phone and persistent panels on tablet.

| ID | Screen | Primary job | Key entry |
|---|---|---|---|
| H-01 | Home Overview | Resume work and create a composition | App launch |
| H-02 | Projects | Find and manage all saved projects | Home tab |
| H-03 | New Composition | Define initial composition settings | Home action |
| E-01 | Editor Workspace | Compose, animate, and inspect layers | Open project |
| E-02 | Timeline Focus | Perform precise layer/time operations | Editor timeline expand |
| E-03 | Property Inspector | Edit selected layer and property values | Select layer/property |
| E-04 | Graph Editor | Edit temporal/spatial animation curves | Animated property |
| E-05 | Effects Browser | Find and add compatible effects | Add effect |
| E-06 | Effect Inspector | Configure an effect and its parameters | Select effect |
| E-07 | Text Workspace | Edit text content and typography | Add/select text |
| E-08 | Shape Workspace | Edit vector paths and shape operators | Add/select shape |
| E-09 | Mask Workspace | Create and edit masks/mattes | Add/select mask |
| E-10 | Audio Workspace | Inspect audio, waveform, and automation | Select audio layer |
| I-01 | Import Picker / Inspection | Choose assets and inspect compatibility | Import action |
| I-02 | Import Report | Review imported, mapped, unsupported, and preserved data | Import completion |
| I-03 | Missing Dependencies | Relink missing footage/fonts/resources | Open/import validation |
| A-01 | Assets | Find and manage project resources | Main navigation |
| X-01 | Export Settings | Configure output and validate capability | Render/export |
| X-02 | Render Queue | Monitor jobs and inspect failures/results | Start export |
| S-01 | Settings | Configure app/editor/engine preferences | Main navigation |
| S-02 | Diagnostics | Inspect capability, logs, and support report | Settings/support |

The screen inventory is exhaustive at the workspace level, not a claim that every advanced tool is already fully researched. Feature-specific screens remain gated by the research and engine specification.

## 4. Core user flows

### 4.1 First launch to first composition

1. Launch Astra into Home Overview.
2. Show an intentional empty state with a primary New Composition action and a secondary Import Project action.
3. New Composition opens a single-page form with presets and advanced disclosure.
4. User chooses format, dimensions, pixel aspect ratio, frame rate, duration, and background.
5. Validation shows the active capability limit and rejects invalid values with field-level messages.
6. Create persists the project/composition and opens Editor Workspace.
7. The viewer shows the composition frame; the timeline shows the root composition and an empty layer state.
8. The contextual add dock offers only supported layer/source types.

Success condition: a real project is persisted and can be closed and reopened without losing its composition settings.

### 4.2 Import media into a composition

1. User invokes Import from Editor or Assets.
2. Native document/media picker opens without abandoning the current project context.
3. Astra probes the selected media before creating project references.
4. Inspection shows type, duration/dimensions, streams, frame rate, color metadata, and any unsupported conditions that can be detected.
5. User confirms import or cancels.
6. Imported assets appear in Project Media.
7. User adds the asset to the active composition.
8. The new layer appears in the timeline and viewer.

Failure handling: unsupported or corrupt media receives a clear diagnostic. Do not create a fake thumbnail or a playable-looking layer when decode is unavailable.

### 4.3 Import an AEP/AEPX project

1. User chooses Import Project.
2. Astra identifies the actual format from content, not just the extension.
3. A read-only parse phase reports progress and remains cancellable.
4. Parser diagnostics distinguish malformed input, unsupported version/record, unknown preserved data, and recoverable omissions.
5. Astra builds a compatibility report before committing the imported project.
6. Report separates project structure, compositions, layers, properties, effects, media dependencies, expressions, and other feature families.
7. User chooses whether to continue with a complete, partial, or blocked import where policy permits.
8. Import occurs transactionally into a new Astra project; the source file remains unchanged.
9. Missing media/fonts/effects are presented in a dependency resolution step.
10. The imported project opens with a persistent import-status indicator and access to the full report.

Never imply that an opaque preserved effect is rendered correctly. Preserve original data and show its compatibility state.

### 4.4 Import an FFX preset

1. User selects an FFX file from an effect/preset action.
2. Astra identifies it as an animation preset, not a project.
3. Parser inspects the preset without executing expressions or scripts.
4. A preview report identifies target properties, effect dependencies, expressions, and unsupported content.
5. User selects a compatible target layer/property where required.
6. Application is transactional and undoable.
7. Resulting properties/keyframes appear in the inspector and timeline.
8. Unsupported or opaque data is reported and preserved when possible.

Applying an FFX must never partially mutate a layer without a clear rollback boundary.

### 4.5 Edit and animate a property

1. User selects a layer in the viewer or timeline.
2. Inspector shows only properties relevant to that layer type.
3. User edits a numeric value directly or through a precision control.
4. Auto-key state is explicit; keyframe insertion is visible and undoable.
5. Animated properties expose keyframe navigation and graph access.
6. Graph Editor opens in value or speed mode where applicable.
7. Handles are manipulated with touch precision affordances and numeric alternatives.
8. Closing Graph Editor restores prior timeline context.

### 4.6 Export a composition

1. User invokes Render/Export.
2. Export Settings separates composition properties from output properties.
3. User chooses container, video/audio codec, dimensions, frame rate, quality/bitrate, color, and destination where supported.
4. Capability validation checks the full encoder/container/profile combination on the current device.
5. Unsupported combinations are explained and alternatives are offered without silently changing quality.
6. A summary shows expected output configuration and estimated size when reliable.
7. User queues the render.
8. Render Queue reports progress, cancellation, failure diagnostics, and output validation.
9. Completed jobs expose open/share/reveal actions supported by the platform.

## 5. Home and project browser

### Home Overview

- App bar with Astra identity, search, and profile/account entry only if accounts exist.
- Prominent New Composition action.
- Recent Projects with a View All action.
- Optional storage/recovery notices only when actionable.
- No fabricated projects or placeholder thumbnails.

### Projects

- Search across project name and supported metadata.
- Sort by last opened, last modified, name, or creation date.
- Filters by composition dimensions, frame rate, and project state when metadata exists.
- Grid/list presentation selected according to available width and thumbnail legibility.
- Project actions: open, rename, duplicate, move, archive if supported, delete with confirmation.
- Project deletion does not silently delete external source media.
- Missing-media and recovery badges must be actionable and accessible.

## 6. New Composition form

Required fields:
- Project/composition name.
- Preset: 16:9, 9:16, 1:1, 4:5, 4:3, Custom.
- Width and height.
- Pixel aspect ratio, default Square Pixels.
- Frame rate, including supported presets and custom entry.
- Duration with explicit frame-aware timecode.
- Background mode and color.

Advanced disclosure:
- Color/working space and bit depth, when specified by the engine.
- Preview defaults.
- Audio settings.
- Editing defaults.

Validation:
- Positive dimensions and duration.
- Runtime capability limits.
- Valid rational frame rate.
- No ambiguous seconds-versus-frames input.
- Preset changes update related fields as one transaction.
- Custom mode preserves current values.
- Create is disabled until required fields validate.

## 7. Editor workspace

### Default phone layout

1. Compact header: back, composition/project title, save state, undo/redo, workspace menu, render.
2. Viewer: docked above timeline; fit/zoom, overlays, guides, selection bounds, preview status.
3. Transport: play/pause, frame step, current time/timecode, marker/keyframe navigation.
4. Timeline: ruler, playhead, root composition track, visual layers, audio group, keyframes, markers, work area, cache status.
5. Contextual bottom dock: Add, Transform, Effects, Animate, Layer actions; exact actions depend on selection and supported feature state.
6. Inspector: sheet/drawer or focused panel; never permanently compress the viewer and timeline to fit all parameters.

### Tablet layout

- Persistent viewer/timeline split when space allows.
- Resizable inspector and project/media panels.
- Optional navigation rail and floating tool palettes.
- Pointer hover, right-click/context menus, drag-and-drop, keyboard shortcuts.
- Layout adapts to window size and orientation, not device model alone.

### Timeline modes

- Compact: viewer and essential layer rows.
- Expanded: more layer rows and property tracks.
- Full-screen: timeline-focused editing while preserving composition time and selection.

Mode changes must preserve timeline scale, offset, selected layers, playhead time, scroll, and active edit transaction.

### Timeline invariants

- One shared immutable time-to-pixel transform is computed per frame and passed to ruler, playhead, layer lanes, clips, keyframes, cache strip, and graph editor.
- No independent scale/offset calculations in child components.
- Frame snapping and all drag operations use the project rational timebase.
- Root composition track is visually distinct from ordinary layers.
- Audio rows are visually grouped at the bottom without changing actual compositing or layer-order semantics.
- Reorder, trim, slip, stretch, split, move, duplicate, precompose, and delete are undoable.
- Layer information has a compact mode and expanded details; gesture-only operations have accessible alternatives.
- A layer cannot be dragged to a negative composition time unless a researched engine rule explicitly permits it.
- Layer bar duration is derived from source/layer timing and composition semantics, not from visual row width guesses.

## 8. Property inspector

Inspector groups are contextual and collapsible:
- Layer identity/source and timing.
- Transform.
- Layer-specific properties.
- Effects.
- Masks/mattes.
- Parenting/blending.
- Animation/keyframes.

Every property control must expose:
- Label and accessible name.
- Value and unit.
- Direct numeric editing where practical.
- Valid range or constraint when known.
- Animated/static state.
- Keyframe add/remove/navigation affordance where animatable.
- Reset behavior and undo integration.
- Unsupported/opaque status if imported but not editable.

Control types are selected from property schema: numeric, vector, angle, color, toggle, enum, text, path, reference, and grouped properties. Do not invent types or ranges for properties not yet decoded.

## 9. Graph Editor

Modes:
- Value graph.
- Speed graph.
- Spatial path view for spatial properties.

Requirements:
- Axis labels and units match the selected property.
- Multi-dimensional properties are distinguishable by component.
- Selected keyframes and handles have visible hit regions.
- Touch precision mode magnifies the local handle region without changing the underlying data.
- Numeric handle/ease editing is available where supported.
- Interpolation type is exposed per keyframe/segment.
- Snap behavior and time coordinate are shared with the main timeline.
- Undo/redo applies to graph edits.
- Graph mode does not silently change interpolation merely by opening or closing it.

Exact AE curve semantics must be confirmed during research before the graph's data contract is frozen.

## 10. Effects and reusable presets

### Effects Browser

- Search and category filters.
- Effect name, concise description, compatibility status, and install state.
- Distinguish native, imported, third-party, unavailable, and failed packages.
- Show required backend/capability when known.
- Adding an effect creates an explicit ordered stack entry and undo transaction.

### Effect Inspector

- Group parameters by effect-defined sections.
- Render controls from typed parameter metadata.
- Show defaults, units, ranges, enum labels, animation support, and validation.
- Per-effect enable/disable and bypass.
- Reset parameter and reset effect.
- A failed effect must not disable unrelated effects.
- Unsupported imported effects remain visible with diagnostics and preserved raw data where possible.

## 11. Text, shapes, masks, and audio workspaces

These are focused editing modes entered from a selected layer or Add action.

Text:
- Content editor, font family/weight/style, size, alignment, paragraph controls, fill/stroke, tracking/leading, and animator access when supported.
- Missing fonts are surfaced with fallback status.
- Text changes are undoable and preserve editable text where possible.

Shapes:
- Shape hierarchy, path selection, fill/stroke/gradient, transform, and supported operators.
- Path editing provides vertex/tangent selection and precision controls.
- Do not expose operators before engine semantics are specified.

Masks:
- Mask list and per-mask mode, inversion, opacity, feather, expansion, and path editing where supported.
- Track mattes are separate layer relationships, not conflated with masks.
- Unsupported mask modes remain visible in import diagnostics.

Audio:
- Waveform, source timing, gain/pan, mute/solo, and automation when supported.
- Waveform is a cache/visualization, not authoritative audio data.
- Audio automation uses sample/timebase semantics specified by the engine.
- Show decode/playback limitations explicitly.

## 12. Import and compatibility experience

### Import picker and inspection

Before committing an import, display:
- Detected format and actual signature.
- File name and size.
- Detected version markers when available.
- Media dependency count/status.
- Parse progress and cancellation.
- Warnings for malformed, unsupported, or suspicious structures.

### Compatibility report

Organize by:
1. Project/composition structure.
2. Footage/assets.
3. Layers and switches.
4. Transform and general properties.
5. Keyframes and interpolation.
6. Effects and effect parameters.
7. Masks, mattes, shapes, and text.
8. Expressions/scripts.
9. Cameras, lights, and 3D.
10. Audio.
11. Color and render settings.
12. Unknown/opaque records.

Each item has one status:
- Fully mapped and editable.
- Mapped with approximation.
- Preserved as opaque data.
- Recognized but unsupported.
- Missing dependency.
- Malformed/unreadable.

Report importability separately from renderability and editability. A project can be structurally imported while containing effects or expressions Astra cannot execute or render.

### Missing dependencies

- List missing footage, fonts, effects, and external resources separately.
- Offer relink one-by-one and relink-folder/search workflows where safe.
- Match candidates using safe metadata and optional hashes.
- Show path and metadata before confirmation.
- Never auto-fetch arbitrary network resources.
- Never replace an asset silently.
- Preserve unresolved references and allow the user to continue only when the import policy permits.

## 13. Export and render queue

Export Settings:
- Container and video/audio codec selection.
- Resolution, frame rate, bitrate/quality mode, color, audio layout, and destination.
- Quick Export presets plus Advanced settings.
- Only show combinations validated by the runtime capability registry.
- Explain unavailable codecs and fallback choices.
- Separate composition frame rate from export frame rate.
- Do not claim that 4K/120 fps is available unless the active encoder path supports the complete configuration.

Render Queue:
- Job name, composition, output path, format, progress, elapsed time, estimated remaining time only when reliable, and status.
- States: queued, preparing, rendering, finalizing, validating, completed, failed, canceled.
- Retry and cancel only when supported by job state.
- Completed outputs are validated before being labeled successful.
- History includes diagnostics and output metadata.

## 14. Settings and diagnostics

Settings categories:
- General and accessibility.
- Editor behavior.
- Preview/performance.
- AI capability and model storage.
- Media/import/proxy.
- Export/render.
- Storage/cache.
- About/licenses/support.

Diagnostics screen:
- App version/build.
- OS/device capability summary.
- Graphics backend and feature level.
- Codec/encoder capabilities.
- AI backend/capability tier.
- Memory/storage/thermal state where available.
- Recent errors and export/import diagnostics.
- Exportable redacted support report.

Diagnostics must not include media contents, secrets, access tokens, or full private paths unless the user explicitly chooses to include them.

## 15. Global state and interaction contracts

Every interactive component must define:
- Default.
- Focused/hovered where applicable.
- Pressed.
- Selected.
- Disabled.
- Loading.
- Success.
- Warning.
- Error.
- Empty/unavailable.

Rules:
- Every destructive action has confirmation proportional to impact.
- Canceling a parse/import/export leaves a known, consistent state.
- Long-running work is cancellable where safe.
- Errors identify the failed operation and next available action.
- Autosave/recovery state is visible but not intrusive.
- No operation silently changes project settings to fit device limitations.
- No color-only communication; pair color with labels/icons/text.
- Use haptics selectively for snapping, keyframe insertion, and discrete changes.
- Respect reduced motion, dynamic text size, safe areas, keyboard, screen readers, and touch target requirements.
- Keyboard/pointer alternatives exist for important editing operations on supported platforms.

## 16. Responsive behavior matrix

| Context | Phone compact | Phone landscape | Tablet compact window | Tablet expanded |
|---|---|---|---|---|
| Home | Single-column or narrow grid | Wider grid | Grid + optional rail | Grid + details pane |
| Projects | List/grid with contextual menu | Multi-column grid | Grid + optional preview | Grid + preview/details |
| Editor | Viewer above expandable timeline | Wider timeline/editor | Viewer/timeline with inspector sheet | Resizable viewer, timeline, inspector |
| Inspector | Bottom sheet/focused page | Side sheet where space permits | Persistent side panel optional | Persistent resizable panel |
| Graph | Full focused screen | Viewer minimized or hidden by choice | Focused panel | Docked panel or focused screen |
| Export | Full page/sheet | Full page | Side-by-side summary/settings | Settings + live summary/queue |

All transitions preserve edit state. Breakpoints are based on available window dimensions and size classes, not hard-coded device names.

## 17. UI acceptance criteria

A screen is ready for implementation review only when:
- Its purpose and entry/exit paths are defined.
- All visible actions have operation contracts.
- Empty/loading/error/success/disabled states are specified.
- It maps to researched AE behavior or is explicitly an Astra-specific addition.
- Phone portrait, phone landscape, and tablet layouts are described.
- Safe area, keyboard, accessibility, and focus behavior are specified.
- It does not expose unsupported engine capabilities as active.
- It preserves project state and integrates with undo where appropriate.
- Import/export errors are recoverable and understandable.
- A testable acceptance checklist exists.

## 18. Open decisions and research dependencies

The following remain open until research or engine contracts resolve them:

- Exact AEP/AEPX property mappings and how opaque imported data is surfaced in inspectors.
- Exact FFX target selection, application semantics, and expression handling.
- Expression language and sandbox behavior.
- Full 3D versus staged 2.5D feature scope.
- Detailed mask, track matte, text animator, shape operator, and effect parameter semantics.
- Exact graph editor speed/influence behavior and spatial tangent conventions.
- Whether any render queue operation can pause/resume safely.
- Final project package UX for embedded versus linked assets.
- Account/cloud sync behavior, if introduced.

Do not resolve these by UI guesswork. Keep them as explicit product decisions with owners and evidence.

## 19. Review checklist

- [ ] Navigation and screen inventory reviewed.
- [ ] Home, Projects, and New Composition reviewed.
- [ ] Editor workspace and timeline modes reviewed.
- [ ] Inspector and graph editor reviewed.
- [ ] Effects, text, shape, mask, and audio workspaces reviewed.
- [ ] AEP/AEPX/FFX import and compatibility flows reviewed.
- [ ] Missing dependency and relink flows reviewed.
- [ ] Export settings and render queue reviewed.
- [ ] Settings and diagnostics reviewed.
- [ ] Phone/tablet responsive behavior reviewed.
- [ ] Accessibility and error-state requirements reviewed.
- [ ] AE-to-Astra behavior matrix cross-referenced.
- [ ] Research-dependent decisions resolved or explicitly deferred.
- [ ] User approval received before implementation.
