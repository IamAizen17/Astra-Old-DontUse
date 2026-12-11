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


## 12. Astra mobile visual direction

Astra uses an original mobile-first visual system informed by the information hierarchy and editing concepts of Adobe After Effects. The goal is recognizable professional compositing software, not a pixel-for-pixel reproduction of Adobe's interface. Do not copy Adobe logos, product marks, proprietary artwork, screenshots as shipped assets, or protected UI assets. Reference images in this document are research material only.

### 12.1 Visual principles

- Dark-first, AMOLED-friendly surfaces with near-black application backgrounds and layered charcoal panels.
- Compact, information-dense typography for technical metadata, timeline labels, property names, and controls. Use a clear larger type scale only for page titles and primary actions.
- Neutral greys form the majority of the interface. Use a restrained violet accent derived from the Astra brand mark for active focus, selection, and primary actions; reserve semantic colors for statuses such as cache readiness, warnings, and errors.
- Prefer thin separators, subtle surface contrast, and clear alignment over decorative card borders, gradients, glow, or excessive rounding.
- Use compact radii for functional panels and controls. Larger radii are acceptable for modal sheets and touch targets where they improve ergonomics.
- Maintain consistent spacing tokens based on a 4 px unit, with 8 px as the normal spacing increment.
- Icons must be consistent in stroke weight and meaning. Pair unfamiliar icons with labels or accessible descriptions.
- Show real project thumbnails and media previews where available. Empty states must be designed intentionally and must not use fabricated project data.
- The visual system must scale from phone to tablet without simply enlarging phone controls.

### 12.2 Initial design tokens

These are starting tokens. Validate contrast, legibility, OLED behavior, and device rendering before treating them as final. The shipped Astra mark and brand sheet in `docs/` define the brand palette: violet `#D8B4FE`, `#A855F7`, `#6D28D9`, near-black `#0B0A12`, and white `#F5F3FF`. The interface uses these colors selectively; it does not reproduce the logo's glow as a persistent screen effect.

| Token | Initial value | Usage |
|---|---|---|
| App background | `#0D0E11` | Main application canvas |
| Primary panel | `#191B20` | Editor panels and page sections |
| Raised surface | `#252830` | Cards, inputs, selected containers |
| Elevated surface | `#343842` | Menus, selected rows, raised controls |
| Primary text | `#F1F2F5` | Titles and primary values |
| Secondary text | `#A5AAB4` | Supporting labels and metadata |
| Muted text | `#858B96` | Hints and secondary metadata |
| Divider | `#30333A` | Panel and row separators |
| Accent | `#A855F7` | Focus, selection, primary action |
| Success | Semantic green | Completed/cache-ready state |
| Warning | Semantic amber | Performance or compatibility warning |
| Error | Semantic red | Invalid input and failures |

Do not encode status using color alone. Pair semantic color with text, iconography, or another non-color cue. Validate text and control contrast against WCAG guidance and platform accessibility expectations.

### 12.3 Navigation model

The main application destinations are:

1. **Home** — project browser and entry point.
2. **Assets** — project media, effects, models, and plugins.
3. **Settings** — application, editor, performance, media, and account preferences.

The **Editor** is a focused workspace opened from a project, not a permanent tab in the main navigation. **New Composition** is a creation flow launched from Home and may also be invoked from the Editor when creating a nested composition. Navigation must preserve unsaved editor state and return to the correct project context.

On compact phones, use a bottom navigation bar for Home, Assets, and Settings. Do not put the New Composition action in the navigation bar; expose it as the prominent Home action. On tablets, a navigation rail or compact sidebar may replace the bottom bar when space permits.

### 12.4 Home and project browser

Purpose: reopen work quickly and create a composition with minimal friction.

Structure:
- Top app bar with Astra identity, search, settings shortcut, and account/profile entry if accounts are implemented.
- Page heading and short workspace descriptor.
- Prominent **New Composition** action.
- A Home-level tab strip with **Overview** and **Projects**. Overview is the dashboard; Projects is the dedicated full project browser.
- Recent Projects section on Overview with a View All action that opens the Projects tab.
- Projects tab lists every saved project, not only the recent subset. It supports search, sorting, filtering, and project management.
- Responsive project grid/list showing actual thumbnail, project name, dimensions, frame rate, duration, and last-opened/modified metadata.
- Main navigation for Home, Assets, and Settings. The Projects tab belongs inside Home and is not a separate bottom-navigation destination.

Behavior:
- Opening a project resumes its last saved workspace state where safe and supported.
- Project cards expose open, rename, duplicate, move, and delete actions through a contextual menu. Destructive actions require confirmation and must not silently delete source media.
- Search filters project names and supported metadata.
- The Projects tab supports sorting by last opened, last modified, name, and creation date; optional filters include project type, frame size, and frame rate.
- Project actions include open, rename, duplicate, move to folder, archive where supported, and delete with confirmation. Deleting a project must not silently delete original external media.
- Include deliberate empty, loading, unavailable-thumbnail, missing-media, and error states.
- Recent projects must be sorted from persisted project metadata, not hard-coded sample content.
- The Home Overview and Projects tab share one project repository/query source; they must not maintain separate inconsistent project lists.

Phone layout:
- Single-column list or two-column grid depending on available width and thumbnail legibility.
- Keep the New Composition action visible without forcing excessive scrolling.
- Use compact metadata and avoid large promotional panels.

Tablet layout:
- Wider multi-column project grid with a persistent navigation rail where appropriate.
- Optional project details/preview pane when a project is selected.

### 12.5 New Composition page

Purpose: create a composition using familiar, explicit After Effects-style composition settings rather than a generic multi-step project wizard.

The page or sheet contains:
- Composition name.
- Preset selector: 16:9, 9:16, 1:1, 4:5, 4:3, and Custom.
- Width and height in pixels.
- Pixel aspect ratio, defaulting to Square Pixels.
- Frame rate with supported presets and custom numeric entry.
- Duration using a frame-aware timecode display.
- Background mode and color, including transparent where supported by the composition model.
- Expandable advanced groups for rendering/color management, preview, audio, and editing defaults when those settings are implemented.

Interaction requirements:
- Selecting a preset updates width, height, and any associated defaults as one coherent operation.
- Switching to Custom preserves the current dimensions and allows direct numeric editing.
- Validate positive dimensions, supported maximum dimensions, valid frame rates, and positive duration before enabling Create.
- Duration entry must avoid ambiguity between seconds and frames. Display the active frame rate and use the project's canonical timecode format.
- Show a concise summary of the resulting composition before creation.
- Create must persist a real composition and open it in the Editor. Never show a decorative or inert Create button.
- Preserve user-entered values when opening and closing advanced groups.
- Support keyboard focus, numeric keypad entry, validation messages, and safe-area/keyboard avoidance.

The composition model remains authoritative. UI presets are convenience templates and must not impose hidden rendering limitations.

### 12.6 Editor page

Purpose: provide a professional composition workspace with a mobile interaction model.

Primary structure:
- **Editor header:** back/project navigation, composition name, save/sync state, undo, redo, playback, workspace actions, and render/export entry.
- **Composition viewer:** composition frame on a neutral pasteboard, zoom/fit controls, overlays, guides, selection bounds, transform handles, and preview-quality status.
- **Transport/time controls:** frame-accurate current time, play/pause, frame stepping, and marker/keyframe navigation.
- **Timeline:** time ruler, playhead, layer-information column, layer lanes, keyframes, markers, work area, and cache status.
- **Contextual tool dock:** add/import media, text, shapes, audio, and other supported layer types.
- **Contextual inspector:** selected-layer transform, source, effects, masks, blending, parenting, and other properties relevant to the selected object.

Editor behavior:
- Keep the composition viewer docked above the timeline in the default phone workspace.
- Allow the timeline to expand into a focused/full-screen mode without losing composition time, selection, zoom, scroll, or edit state.
- Make the root composition track visually distinct from ordinary layers.
- Group audio lanes beneath visual layers while preserving the engine's actual layer ordering and compositing semantics.
- Show per-layer identity and switches in a compact information column. Provide accessible alternatives to gesture-only controls.
- Selecting a layer exposes contextual operations. Do not permanently display every possible tool.
- Transform handles manipulate the selected layer in composition space. Viewer navigation gestures must be distinguishable from object manipulation.
- Graph Editor and Time Remapping are dedicated focused modes that preserve the same selected property and timeline timebase.
- Multi-selection, reorder, trim, split, move, snapping, and keyframe manipulation must be undoable and frame-accurate.
- Use a shared timeline coordinate transform for ruler, playhead, layer lanes, clips, keyframes, cache indicators, and graph editor. Compute scale and offset once per frame and pass the same immutable transform to every timeline surface. Independent coordinate calculations are prohibited.
- The preview must communicate rendering, stale-frame, dropped-frame, and quality states without blocking normal editing.
- No placeholder toolbar control may appear functional if it is not connected to an implemented operation.

Phone layout:
- Prioritize viewer and timeline, with inspectors presented as contextual sheets, drawers, or focused sub-workspaces.
- Support compact, expanded, and full-screen timeline modes.
- Use touch-sized hit areas while keeping visual controls compact.
- Offer precision-editing mode for numeric values, graph handles, and fine timeline adjustments.

Tablet layout:
- Use a persistent viewer/timeline split when screen dimensions permit.
- Support resizable panel boundaries and optional persistent inspector/property panels.
- Support keyboard shortcuts, pointer hover, context menus, and drag-and-drop where platform APIs allow.

### 12.7 Assets page

Purpose: centralize media and reusable project resources.

Primary sections:
- Search and filter controls.
- Project Media: imported video, audio, images, sequences, and generated assets.
- Effects Library: installed and available effect packages.
- AI Models: model metadata, compatibility, download state, and capability availability.
- Plugins: installed extensions and their permissions/compatibility.

Behavior:
- Filters and search must operate on real indexed asset metadata.
- Media tiles show genuine thumbnails/waveforms, file type, dimensions or duration, and relevant size information.
- Import supports the platform's document/media picker and reports unsupported, missing, or unreadable media clearly.
- Asset details expose source path/URI, decode compatibility, proxy state, and usage where available.
- Model entries must show whether the device can run the model and which execution backend is selected. Never imply GPU acceleration when the active runtime is CPU.
- Effect and plugin entries must distinguish installed, available, incompatible, disabled, and failed states.
- Deleting an asset from a project must clearly distinguish removing a project reference from deleting the original source file.

### 12.8 Settings page

Purpose: expose application and engine preferences through categorized, searchable settings.

Categories:
- **General:** appearance, language, accessibility, notifications, shortcuts.
- **Editor:** preview quality, timeline behavior, snapping, gestures, workspace defaults.
- **Performance:** GPU backend, CPU fallback, memory budget, cache limits, diagnostics, thermal behavior.
- **AI Processing:** device capability tier, accelerator status, CPU fallback policy, model storage, and AI feature availability.
- **Media & Import:** import behavior, proxy generation, audio handling, supported formats.
- **Export & Rendering:** output defaults, quality, frame rate, color, audio, and render queue behavior.
- **Storage:** project locations, cache directories, cache cleanup, and storage usage.
- **About & Support:** version, licenses, diagnostics export, documentation, privacy, and support.

Settings requirements:
- Each row has a clear title, concise explanation, current value, and disclosure or control.
- Group related settings and provide search for long settings lists.
- Explain performance trade-offs before changing consequential rendering or cache behavior.
- Do not expose unsupported options as active controls.
- Clearly distinguish automatic, forced, and unavailable hardware backends.
- AI settings must reflect the actual capability policy: accelerator-first where validated, CPU/XNNPACK fallback when supported, and complete AI disablement on devices that do not meet validated requirements.
- Dangerous storage and reset operations require confirmation and explain their scope.

### 12.9 Shared interaction and state rules

- Use consistent navigation, headers, typography, spacing, control states, and modal behavior across all pages.
- Define default, pressed, focused, selected, disabled, loading, success, warning, empty, and error states for interactive components.
- Prefer progressive disclosure: expose common actions first and place advanced controls in expandable sections or focused workspaces.
- Every destructive or irreversible action must be clearly labeled and appropriately confirmed.
- Preserve state when moving between related workspaces. Restore scroll, selected asset, selected layer, timeline time, and panel mode where appropriate.
- Use haptics selectively for snapping, keyframe insertion, successful discrete selection, and important state transitions.
- Respect safe areas, system bars, keyboard appearance, display cutouts, dynamic type/font scaling, and reduced-motion preferences.
- Provide accessibility labels, logical focus order, adequate touch targets, VoiceOver/TalkBack support, and keyboard/pointer access where supported.
- Avoid relying on color alone to communicate selection, layer type, cache status, or errors.

### 12.10 Responsive breakpoints and orientation

Do not define layout solely from device model names. Use available width, height, orientation, and window size classes.

- Compact width: bottom navigation, single-column browsing, contextual editor inspectors, and expandable timeline.
- Medium width: wider project grid, optional navigation rail, and partially persistent inspector.
- Expanded width: multi-panel editor with resizable viewer, timeline, and inspector regions.
- Landscape phone: editor-first layout with more timeline width; browsing pages remain functional.
- Portrait tablet: use available width intelligently; do not force a landscape-only editor.
- Layout transitions must preserve selection and editing state.

### 12.11 Screen acceptance checklist

A page is not accepted based on a static mockup alone. Verify:
- The page matches the shared visual tokens and component rules.
- All visible controls perform their advertised operation.
- Phone portrait and landscape, tablet portrait and landscape, and supported window sizes.
- Safe areas, keyboard, system bars, cutouts, and large text.
- Loading, empty, missing-data, permission-denied, and failure states.
- Long project/layer/asset names, large numbers, many layers, and large project collections.
- Accessibility labels, focus order, touch target size, and non-color status cues.
- Navigation preserves project/editor state and handles unsaved changes safely.
- No placeholder content or mock values are presented as real project data.
- Timeline surfaces use the single shared coordinate transform.
- Visual regression checks are paired with interaction and engine integration tests.

## 13. Visual reference images and source material

The links below point to official Adobe documentation containing interface screenshots or visual examples. They are reference material for hierarchy, terminology, and workflow behavior, not assets to copy into Astra. Some PDF screenshots document older desktop releases; use them for structural concepts only and verify current behavior against the live documentation.

| Astra area | Reference image / source | What to study |
|---|---|---|
| Home and project browser | [After Effects Home screen, Adobe reference PDF, page 38](https://helpx.adobe.com/content/dam/help/en/pdf/after_effects_reference.pdf#page=43) | Dark project entry screen, navigation, project creation, onboarding hierarchy. PDF page numbering and viewer page index may differ. |
| Workspace and panel hierarchy | [After Effects workspace and panels](https://helpx.adobe.com/after-effects/desktop/get-started/get-familiar-with-the-interface/workspaces-panels-viewers.html) | Panel hierarchy, workspace organization, Home navigation, Learn workspace. |
| Composition creation and settings | [Composition basics](https://helpx.adobe.com/after-effects/desktop/work-with-compositions/composition-settings/composition-basics.html) | Composition dimensions, frame rate, pixel aspect ratio, duration, composition ownership. |
| Composition viewer and timeline | [Composition basics and Timeline panel overview](https://helpx.adobe.com/after-effects/desktop/work-with-compositions/composition-settings/composition-basics.html) | Viewer-to-timeline relationship, time ruler, current-time indicator, layer controls. |
| Timeline and work area | [After Effects reference PDF, work-area markers, page 162](https://helpx.adobe.com/content/dam/help/en/pdf/after_effects_reference.pdf#page=167) | Time ruler, work-area range, playhead, layer duration bars. |
| Layer properties and disclosure | [After Effects reference PDF, layer properties, pages 198–199](https://helpx.adobe.com/content/dam/help/en/pdf/after_effects_reference.pdf#page=198) | Layer hierarchy, expandable property groups, transform/effect organization. |
| Project/media workflow | [After Effects interface overview](https://www.adobe.com/learn/after-effects/web/aftereffects-workflow-terminology) | Project panel, Composition panel, Timeline panel, active panel indication. |
| Preview and cache feedback | [Preview in real time as you make adjustments](https://www.adobe.com/learn/after-effects/web/uninterrupted-preview) | Preview responsiveness, cache progress feedback, editing while previewing. |

When capturing or adding new reference images:
- Prefer official product documentation and clearly identified, publicly accessible sources.
- Record the source URL, product/version, capture date, and the specific UI behavior being referenced.
- Do not commit copyrighted screenshots as Astra product assets unless the license explicitly permits redistribution.
- Keep reference images in a clearly named research-only location if local copies are necessary; do not bundle them into the app.
- Astra's shipped UI must use original components, icons, typography choices, and artwork.


## 14. Resolution, frame-rate, media encoding, and export experience

Astra's product target is high-quality mobile composition and export, with support planned up to **UHD 4K (3840 × 2160) and 120 frames per second**. These are upper product targets, not a guarantee that every device can preview or encode every combination. The application must derive usable limits from device type, OS version, hardware encoder capabilities, thermal/memory headroom, and the selected codec/profile.

### 14.1 Device-dependent composition limits

- **iPhone:** expose composition and export dimensions up to UHD 4K (3840 × 2160) as the platform product ceiling. The actual export capability for a specific iPhone model, codec, profile, frame rate, and bitrate must still be checked at runtime. Do not imply that every iPhone can encode 4K at 120 FPS.
- **iPad:** derive the supported maximum from the exact device and encoder capability profile. Do not blindly inherit iPhone limits or assume every iPad has a higher ceiling.
- **Android phones and tablets:** derive limits from the actual device class and reported encoder capabilities. The maximum may vary by SoC, vendor codec, profile/level, OS, thermal state, and supported input format. Do not offer a universal Android resolution ceiling.
- **Shared upper target:** 120 FPS composition/export support, subject to the active device/codec combination. The supported frame-rate list must be capability-driven rather than a hard-coded promise.
- UHD 4K means 3840 × 2160 in this specification. DCI 4K (4096 × 2160) is not included in the initial mobile ceiling unless explicitly added after device validation.
- The composition frame rate, preview playback rate, source-media frame rate, and export frame rate are separate values. A 120 FPS composition must not be presented as proof of 120 FPS real-time preview.
- The composition UI may show the product's planned maximum, but unavailable combinations must be disabled or clearly marked with the reason. Never silently clamp dimensions or frame rate.

### 14.2 Capability negotiation and user feedback

Before enabling an output combination, query and validate:
- Encoder implementation and whether it is hardware or software.
- Codec, profile, level, bit depth, chroma format, and color/HDR support.
- Maximum supported width/height, alignment constraints, frame rate, and bitrate.
- Supported rate-control modes and relevant compression properties.
- Input pixel format and conversion requirements.
- Audio encoder, sample rate, channel count, and bitrate capabilities.
- Container/muxer compatibility and metadata requirements.
- Current thermal, memory, and resource constraints where available.

The capability result must be a validated combination, not independent maxima combined into a configuration the encoder cannot actually run. If a requested configuration is unsupported, explain which setting is incompatible and suggest the nearest valid alternative. Do not silently downgrade quality, bit depth, frame rate, or resolution.

### 14.3 Export page and render queue

Use a two-level export experience inspired by the Aether Editor export direction:

- **Quick Export:** sensible presets, output destination, concise format/quality summary, estimated file size, and one clear render action.
- **Advanced Export:** explicit container, video codec, profile/level where supported, resolution, frame rate, bitrate/quality mode, keyframe interval where supported, color/HDR options, audio codec, sample rate, channels, and audio bitrate.
- Presets should include practical low-size, balanced, high-quality, and custom configurations. Presets are starting points, not universal quality guarantees.
- Provide manual bitrate entry with units and validated min/max bounds. Display whether the value is a target/average bitrate or a constant bitrate setting.
- Offer VBR and CBR only where the selected encoder exposes them. Multipass encoding is optional and only shown where genuinely supported.
- Provide an estimated output size based on duration, target video/audio bitrates, and container overhead. Label it as an estimate.
- Provide a short explanation when higher bitrate increases file size and may not improve quality once the source or codec is the limiting factor.
- The render queue supports multiple jobs, progress, pause/resume/cancel where the backend permits, retry, failure diagnostics, and export history.
- Preserve export settings as reusable presets, with explicit reset/default behavior.
- Rendered output must be validated for dimensions, frame count, timestamps, audio/video synchronization, codec/profile, bitrate behavior, color metadata, and container integrity.

### 14.4 Planned container and codec coverage

Astra should support a broad, capability-gated set of formats. The following are targets for investigation and implementation, not a claim that every platform or device can encode them:

| Category | Initial targets | Notes |
|---|---|---|
| Containers | MP4, MOV, WebM; MKV as a later/conditional target | Container support depends on muxer, stream compatibility, metadata, and platform policy. |
| Video codecs | H.264/AVC, H.265/HEVC, VP9, AV1; ProRes as a platform/device-gated professional option | Distinguish encoder from decoder availability. Do not expose an encode option merely because import/decode works. |
| Audio codecs | AAC, PCM; Opus and ALAC as capability/format-gated options | Validate codec/container combinations, sample rate, channels, and bit depth. |
| Color and bit depth | SDR 8-bit baseline; 10-bit/HDR where the full render, encoder, container, and playback path support it | Do not claim HDR or 10-bit based only on an encoder name. |
| Rate control | VBR and CBR where supported; quality-based modes where exposed | Show only modes accepted by the selected encoder. |

Software encoding may extend format coverage where a hardware encoder is unavailable, but it must be explicitly selected or clearly disclosed, license-reviewed, cancellable, and guarded by memory/thermal/performance policy. Hardware encoding is preferred when the selected configuration is supported and quality is acceptable. Do not assume a software fallback can sustain 4K/120 FPS on a mobile device.

### 14.5 Bitrate and quality policy

- Provide quality presets plus an advanced custom bitrate control.
- The custom control must support appropriate units (Kbit/s or Mbit/s), direct numeric entry, and a precision slider/ruler with tick marks and a clear numeric value, following the precision-control interaction explored in Aether.
- Derive valid bitrate bounds from codec, dimensions, frame rate, profile, and encoder capabilities. Avoid one universal bitrate table for every codec/device.
- Warn when bitrate is likely too low for the selected resolution/frame rate or exceeds the encoder's supported maximum.
- Do not promise that maximum bitrate always means maximum visual quality. Source quality, codec efficiency, bit depth, chroma, motion complexity, and encoder implementation matter.
- Where supported, allow advanced users to select rate-control mode and keyframe/GOP interval. Keep profile/level and advanced codec controls out of Quick Export.
- Estimate file size and show the effect of bitrate changes before starting the render.

### 14.6 Aether-informed interaction patterns

Astra may adopt and adapt the following ideas from the Aether Editor product direction. This is design inspiration, not an instruction to copy Aether implementation code or assume its features are complete:

- **Project management:** a dedicated all-projects browser, recent-project overview, project metadata, and explicit project actions.
- **Contextual bottom dock:** keep common add/edit actions near the user's working area and change its contents based on selection or workspace.
- **Compact and expanded transform controls:** show quick controls first, with a deliberate expansion path to precise numeric editing.
- **Precision parameter controls:** ruler/tick-based sliders with a center indicator, numeric value, and direct-entry path for values that need accuracy, including bitrate and transform parameters.
- **Expandable timeline:** compact, expanded, and full-screen modes that preserve timeline state.
- **Layer contextual sheet:** tapping a layer opens a focused bottom sheet for its properties and common actions instead of exposing every parameter at once.
- **Preview quality adaptation:** adaptive preview resolution and render scheduling, separate from final export quality.
- **Dedicated render queue and history:** multiple jobs, progress, cancellation/retry, clear failures, and access to completed exports.
- **Simple and advanced export:** a fast preset-driven route for most users and a detailed codec/bitrate/audio route for advanced users.
- **Media import and inspection:** a unified media browser with metadata, thumbnails, waveform generation, proxy state, and explicit source-media handling.

Astra must preserve its own cross-platform architecture and engine boundaries. Aether ideas are interaction/product references; any code reuse requires a separate source, license, dependency, and portability audit.

### 14.7 Acceptance criteria

- iPhone composition/export UI never offers dimensions above UHD 4K; actual model/codec combinations are runtime-validated.
- Android and iPad limits are derived from the actual device/encoder capability profile.
- 120 FPS is offered only for validated combinations; preview performance is reported separately.
- Codec lists distinguish import/decode support from actual export/encode support.
- Unsupported configurations produce a clear explanation and valid alternatives.
- Custom bitrate entry validates bounds and communicates rate-control semantics.
- Quick Export and Advanced Export both produce the same composition content and differ only in exposed settings.
- Render queue operations are cancellable and recoverable where the platform encoder permits.
- Export validation tests verify stream metadata, frame timing/count, audio sync, and output integrity.
- Project Overview and Projects tab display the same persisted project set and correct metadata.

## 15. Detailed UI/UX specification

The screen inventory, navigation map, AEP/AEPX/FFX import flows, compatibility report, missing-dependency handling, editor workspaces, timeline modes, property inspector, graph editor, export flow, diagnostics, responsive behavior, and UI acceptance criteria are expanded in [UI/UX Specification](ui-ux-specification.md).

The detailed specification is a draft. AEP/FFX-dependent behavior remains gated by Phase A research, and implementation remains gated by review and approval of Phases A-C.

The feature-by-feature mapping from After Effects concepts to Astra entry points, controls, mobile adaptations, states, and research dependencies is maintained in [AE-to-Astra UI Interaction Matrix](ae-to-astra-ui-matrix.md).

Official Adobe workflow research and the resulting UI readiness boundary are documented in [After Effects Official UI Research Review](ae-official-ui-research-review.md). It identifies additional property/timeline, graph, asset/proxy, text animator, matte, render queue, color, workspace, and project portability requirements.

## 16. Additional UI/UX research addendum

The detailed UI/UX specification now includes current Adobe and Apple findings for contextual Properties, Timeline switches and shy-layer behavior, saved workspaces and locked viewers, composition guides, configurable preview behavior/cache indicators, keyboard shortcut discovery, iPad multi-input, multitasking, gesture conventions, and accessibility sizing.

See:
- [UI/UX Specification, Section 20](ui-ux-specification.md#20-additional-uiux-discoveries-and-requirements)
- [AE-to-Astra UI Interaction Matrix, Additional mappings](ae-to-astra-ui-matrix.md#additional-interaction-mappings-from-current-ui-research)
- [After Effects Official UI Research Review, Additional findings](ae-official-ui-research-review.md#additional-official-uiux-findings-11-december-2026)

These remain planning requirements. They do not establish engine support or AEP/FFX parser coverage.
