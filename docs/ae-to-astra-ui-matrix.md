# After Effects to Astra UI Interaction Matrix

**Status:** Draft. This maps researched After Effects concepts to proposed Astra interaction surfaces. It is not an implementation checklist and does not assert that Astra currently supports these features. Exact controls remain conditional where AE semantics or AEP/FFX parsing is still under research.

| Feature/system | AE concept to preserve | Astra entry point | Primary UI affordance | Mobile adaptation | Required state/feedback | Research dependency |
|---|---|---|---|---|---|---|
| Project organization | Project panel, folders, footage, comps | Home > Projects; Assets | Searchable project and asset browser; folder hierarchy; contextual actions | Single-column list/grid; tablet details pane | Empty, loading, missing media, recovery, error | Asset identity and package semantics |
| Composition | Independent dimensions, frame rate, duration, background | New Composition; Editor header | Composition settings page/sheet and composition navigator | Presets first; advanced fields expandable | Invalid dimensions, unsupported capability, unsaved changes | Composition schema and timebase |
| Nested compositions | Composition as a reusable layer/source | Editor > composition navigator | Open nested comp, breadcrumb, replace/enter precomp action | Breadcrumb and focused navigation | Cycle warning, missing nested comp, return context | Graph ownership and cycle rules |
| Layer stack | Typed layers and compositing order | Editor timeline | Layer rows, type icon, label, switches, context menu | Compact layer info column; expanded details on demand | Selected, hidden, solo, locked, shy, unavailable | Layer semantics and render order |
| Layer timing | In/out, start time, stretch, source offset | Timeline Focus | Drag/move, trim handles, slip/stretch commands, numeric timing inspector | Precision mode and frame-step nudge | Snapping, boundary, duration, undo | Rational timebase and source-time mapping |
| Parenting | Child transform inheritance | Property Inspector; timeline relationship control | Parent picker, relationship indicator, parent navigation | Searchable sheet rather than tiny dropdown | Cycle prevention, missing parent, world/local space | Transform-space contract |
| Precompose | Move selected layers into nested composition | Layer context menu | Precompose dialog with name, duration, preserve attributes options | Focused sheet with explicit summary | Preview of changes, undo, failure rollback | Exact AE operation semantics |
| Transform | Anchor, position, scale, rotation, opacity, 3D orientation | Viewer handles; Property Inspector | On-canvas handles plus numeric property controls | Tap-to-select; precision numeric editor | Axis/value, units, animated state, reset | Property value types and coordinate spaces |
| Keyframes | Per-property animated values | Property Inspector; timeline | Add/remove keyframe, previous/next, keyframe diamonds | Larger hit targets and magnified selection | Auto-key state, current keyframe, interpolation | Keyframe schema and time semantics |
| Temporal interpolation | Hold, linear, Bezier, temporal ease | Graph Editor; keyframe context | Per-key interpolation menu and temporal handles | Precision handle mode and numeric fields | Handle type, ease values, invalid constraints | AE speed/influence mapping |
| Spatial interpolation | Motion paths and spatial tangents | Viewer; Graph Editor | Path vertices, tangents, spatial interpolation controls | Focused path-edit mode with zoom | Selected vertex, tangent lock, snapping | Spatial tangent coordinate model |
| Value/speed graphs | Property value and velocity curves | Graph Editor | Value/Speed mode, axes, selected dimensions, handles | Full-screen focused editor on phone | Units, selected dimensions, keyframe state | Exact graph evaluation semantics |
| Expressions | Dynamic property evaluation | Property Inspector > Expression | Expression editor, diagnostics, enable/disable | Dedicated editor with diagnostics sheet | Disabled, valid, error, timeout, unsupported | Sandboxed language and dependency model |
| Effect stack | Ordered effects on layers | Editor > Effects; Inspector | Searchable browser, ordered stack, bypass/enable, reorder | Browser sheet and contextual inspector | Loading, incompatible, failed, bypassed | Effect match names, parameter schemas |
| Effect parameters | Typed effect controls and animatable parameters | Effect Inspector | Schema-driven numeric, vector, color, enum, toggle, group controls | Compact controls; direct numeric editing | Defaults, range, units, animated state, error | AEP/FFX effect mappings |
| Adjustment layers | Effects affecting eligible lower layers | Add dock; timeline | Adjustment-layer creation and stack-range indicator | Clear layer badge and context help | Affected range, excluded layers, bypass | Render dependency/order rules |
| Masks | Paths, modes, feather, expansion, inversion | Mask Workspace; layer inspector | Mask list, path editor, mode and feather controls | Focused path editor | Selected mask, mode, tracking status | Mask record and path semantics |
| Track mattes | Alpha/luma matte relationships | Timeline layer controls | Explicit matte source picker and relationship line | Contextual picker, not tiny inline target | Missing source, invalid relation, matte type | AE version-specific matte semantics |
| Shape layers | Groups, paths, fills, strokes, operators | Shape Workspace | Hierarchy tree and property inspector | Drill-down groups; focused path edit | Selected path/group/operator, unsupported op | Shape graph and operator semantics |
| Text | Source text, typography, paragraph layout | Text Workspace | Content editor and typography inspector | Keyboard-aware focused editor | Missing font, fallback, overflow, unsupported animator | Text document and font model |
| Text animators | Character/range selectors and animated text properties | Text Workspace > Animators | Animator stack and selector/property controls | Dedicated animator panel | Range selection, animated properties, warnings | Animator grammar and timing |
| 3D layers | 3D transforms, camera, lights, depth | Viewer and 3D workspace | Axis gizmo, scene controls, camera/light inspector | Simplified controls; disclose unsupported renderer features | 2D/2.5D/3D capability state | Renderer scope and AE 3D semantics |
| Audio | Audio layers, waveforms, effects, automation | Audio Workspace; timeline | Waveform, gain/pan, mute/solo, automation lanes | Focused audio panel | Decode status, waveform generation, sync | Sample-time and audio graph contract |
| Markers | Layer and composition markers | Timeline ruler/layer rows | Marker lane, marker editor, navigation | Tap marker; contextual edit sheet | Marker time, label, color, duration | Marker data model |
| Work area | Preview/render range selection | Timeline ruler | Work-area handles and range summary | Precision drag and numeric range editor | Active range, out-of-bounds prevention | Render-range semantics |
| Color management | Working/display/output spaces, transfer, bit depth | Composition settings; Export | Explicit color settings and capability warnings | Advanced disclosure | Unsupported transform, HDR availability | Color pipeline and embedded metadata |
| Preview | Preview quality, playback and frame stepping | Viewer; transport | Quality selector, play/step, fit/zoom, status | Adaptive controls and explicit quality label | Rendering, stale, dropped, cached, unavailable | Scheduler and preview/export parity |
| Cache | Reusable frames and derived media | Timeline cache strip; Settings | Per-layer/cache status and cache controls | Minimal strip; detailed diagnostics on demand | Ready, partial, invalidated, not cached | Cache dependency model |
| Proxies | Substitute lower-cost source media | Assets; layer source inspector | Attach/create/switch proxy, source/proxy indicator | Clear source/proxy toggle | Offline, stale, active, generation progress | Proxy mapping and export policy |
| Project portability | Collect files and relink dependencies | Project menu; Import report | Dependency manifest, package/collect action, relink UI | Guided checklist and folder picker | Missing, linked, embedded, checksum mismatch | Package and asset ownership model |
| Render queue | Durable queued render jobs | Export > Render Queue | Job list, progress, cancel/retry, history | Full-screen queue | Queued, preparing, rendering, finalizing, validating, complete, failed | Job persistence and cancellation safety |
| Export | Render settings/output modules | Export Settings | Quick Export presets and Advanced settings | Progressive disclosure | Capability validation, estimated size, output validation | Encoder/container capability registry |
| AI tools | On-device AI operations and model availability | Assets > AI Models; contextual tool dock | Model manager and task-specific tools | Hide unavailable tasks; compact progress | GPU/CPU backend, unsupported device, thermal downgrade | Model/operator/device qualification |

## UI state vocabulary

Use consistent state labels across the matrix:

- **Available:** capability validated and operation enabled.
- **Unavailable:** not supported by the current build/device; explain why.
- **Incompatible:** imported data is recognized but cannot be represented or evaluated.
- **Opaque preserved:** raw data retained, but no semantic editor is available.
- **Approximate:** a documented fallback changes behavior; user must be informed.
- **Missing dependency:** required media/font/effect/model is unavailable.
- **Failed:** operation attempted and failed; include diagnostics and recovery action.

Do not use “supported” as a synonym for “recognized.” Recognition, parsing, editability, preview rendering, and export rendering are separate capability dimensions.

## Cross-cutting interaction rules

1. Every operation is undoable unless explicitly destructive or inherently external; external operations require a confirmation and clear result.
2. All time edits use the same canonical timebase and shared timeline coordinate transform.
3. Viewer manipulation and viewer navigation gestures must not conflict.
4. Important gestures have visible controls or accessible alternatives.
5. Every animated property exposes its keyframe state and navigation.
6. Imported unsupported properties remain discoverable in the compatibility report.
7. No unknown property is silently replaced by a default.
8. Capability checks happen before presenting an action as available.
9. Long operations show progress and safe cancellation.
10. All failure states preserve the last valid project state.

## Review gates

- [ ] Confirm each AE behavior from official documentation or controlled fixtures.
- [ ] Confirm mobile adaptation does not alter project semantics.
- [ ] Link each row to its detailed engine/property contract when Phase C is written.
- [ ] Add UI acceptance tests for each available operation.
- [ ] Review all unavailable/opaque/approximate states.
- [ ] Obtain approval before implementation.

## Additional interaction mappings from current UI research

| AE concept / workflow | Astra entry point | Required controls and behavior | Mobile adaptation | State / acceptance evidence |
|---|---|---|---|---|
| Contextual Properties panel | Selected-layer inspector | Quick transforms, layer-specific controls, reveal-in-Timeline action | Bottom sheet on phone; persistent resizable panel on tablet | Same canonical property ID/value in inspector and Timeline; mixed multi-selection state is explicit |
| Timeline layer switches | Layer metadata strip | Video/audio enable, solo, lock, shy, guide/reference, parent/relationship indicators where supported | Collapsible compact strip on phone; configurable columns on tablet | Shy hides rows only; render exclusion is a separate switch |
| Layer labels and property filters | Timeline toolbar and row metadata | Labels, search, animated-only, modified-only, property search, selected scope | Filter sheet and chips on phone; inline search/filter bar on tablet | Filters operate on indexed model metadata, not display text guesses |
| Named workspaces | Workspace switcher | Compose, Animate, Effects, Text, Audio, Review; save/reset layout | Focused modes on phone; resizable panel presets on tablet | Layout persistence, migration, reset, fallback when panels disappear |
| Pinned/locked viewer | Viewer menu | Pin composition/viewer context while editing another composition | Compact viewer selector on phone; split viewers only when space permits | Explicit edit-target vs monitored-view labels; no ambiguous active composition |
| Composition guides | Viewer overlays | Pixel/percentage guides, edge pinning, color/label, lock, snap, visibility | Precision guide editor sheet on phone; direct drag/inspect on tablet | Percentage guides survive dimension/aspect changes; overlay excluded from render |
| Preview behavior profiles | Transport/preview menu | Range, start position, audio/video, FPS, skip, resolution, overlays, cache-before-play, stop behavior | Quick preset menu plus advanced preview sheet | Runtime playback metrics and cache states; preview quality separate from export |
| Live/low-cost interaction preview | Viewer performance menu | Full update vs reduced-cost interaction mode | Automatic suggestion under load, user-visible state | No stale frame presented as current without indication |
| Keyboard shortcut editor | Settings > Shortcuts / command search | Search, assign, conflict detection, reset, contextual command list | Hardware keyboard aware; touch command search remains available | Shortcut assignment test and discoverability audit |
| iPad pointer and drag/drop | Project/Assets/Editor | Hover, right-click, selection rectangle, Files drag/drop, trackpad gestures | Not applicable as a required phone-only behavior | Pointer and touch paths invoke the same operations |
| Accessibility alternatives | All editing surfaces | Accessible values, focus, keyboard/menu alternatives, precision dialogs | VoiceOver/TalkBack, large text, 44 pt target goal | No essential action depends only on color or a custom gesture |

### Additional cross-cutting rules

1. Quick Properties and Timeline are projections of one canonical property graph, not separate edit models.
2. Workspace layout is user preference state; it must not mutate project content.
3. Viewer overlays and guides are editor UI state unless explicitly committed as composition content.
4. Preview configuration is distinct from export configuration and composition frame-rate settings.
5. Layer visibility, audio enable, solo, shy, lock, guide/reference, and render exclusion must not share an ambiguous toggle.
6. Touch, keyboard, pointer, and Pencil input must dispatch the same semantic command where they represent the same action.
7. Accessibility labels and non-gesture alternatives are required for every essential editing command.
