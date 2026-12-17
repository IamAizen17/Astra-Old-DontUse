# Editor Workspace UI Specification

## Visual reference

The supplied portrait screenshot is the primary reference: near-black application chrome, project title bar, large black composition preview, compact transport row, dark timeline, centered vertical playhead, timecode badge and mint floating add button.

## Regions

### Header
Back affordance, project title, lock control, editor settings and export entry point.

### Composition preview
A stable black canvas placeholder. Future aspect-ratio and zoom controls must not cause unexpected layout shifts.

### Transport
Undo/redo (disabled until command history exists), Full/Fit preview sizing, previous frame, play/pause, next frame, go to start, add layer and fullscreen preview entry.

### Timeline
The empty state follows the reference: a quiet dark timeline with a centered vertical playhead, timecode badge and floating add action. Once layers exist, the timeline reveals its ruler and track rows.

### Add sheet
Video, Audio, Text and Shape. Current actions create UI-only sample rows. Media selection and authoring are not implemented.

## Current interaction acceptance criteria

- Playback toggles the visible play/pause state.
- Frame stepping updates timecode and never goes below frame zero.
- Lock toggles its visible state.
- Preview sizing toggles Full/Fit.
- Add actions create and select a sample layer row.
- Settings and Export disclose their pending integration status.
- Adding a layer reveals the ruler and track rows.

## Out of scope for this UI milestone

Real playback, media import, trimming, dragging, keyframes, effects, audio processing, undo/redo, project persistence and export. These will be connected to the native engine after the editor UI is reviewed.