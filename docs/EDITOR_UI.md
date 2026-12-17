# Editor Workspace UI Specification

## Visual reference
The supplied portrait screenshot defines the initial direction: near-black chrome, project title bar, large black composition preview, compact transport row, dark timeline, centered vertical playhead, timecode badge and mint floating add button.

## Regions
### Header
Back, project title, lock, editor settings and export.
### Composition preview
Stable black canvas placeholder. Future aspect-ratio and zoom controls must not cause unexpected layout shifts.
### Transport
Undo/redo (disabled until history exists), Full/Fit, previous frame, play/pause, next frame, timeline fit placeholder, add layer and fullscreen entry.
### Timeline
Timecode, ruler, track rows, center playhead and floating add action.
### Add sheet
Video, Audio, Text and Shape. Current actions create UI-only sample rows; media selection and authoring are not implemented.

## Interaction acceptance criteria
- Playback toggles play/pause state.
- Frame stepping updates timecode and never goes below frame zero.
- Lock toggles its visible state.
- Fit control toggles Full/Fit.
- Add actions create and select a sample row.
- Settings and Export accurately disclose pending integration.
- Empty state disappears when a sample layer is added.
- Layout remains usable on narrow portrait screens and wider browser/tablet widths.

## Out of scope
Real playback, media import, trimming, dragging, keyframes, effects, audio processing, undo/redo, project persistence and export.