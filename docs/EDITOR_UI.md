# Editor Workspace Specification

## Reference layout

The editor follows the supplied portrait screenshot.

1. **Project header:** back affordance, editable project name, lock, settings and export.
2. **Composition preview:** large black composition canvas with stable bounds.
3. **Transport row:** undo/redo, preview sizing, previous frame, play/pause, next frame, start, add layer and fullscreen preview.
4. **Timeline:** centered playhead, prominent timecode, ruler, layer lanes and floating add button.
5. **Add sheet:** video, audio, text and shape entry points.

## Layout behavior

- Respect iPhone safe areas.
- Keep the preview geometry stable while timeline or contextual controls change.
- Timeline scrolling must not move the playhead.
- Playhead time must not be conflated with horizontal viewport offset.
- The timeline must remain usable on compact phones and expand sensibly on iPad.
- Use tabular timecode digits.
- Maintain accessible labels and minimum practical touch targets.

## Current implementation boundaries

The current layer list is transient UI state only. It is not a project document and does not persist. Play/pause is a presentation toggle; it does not drive media playback. Frame stepping changes the displayed timecode only. Export and settings sheets clearly state that their engine integration is pending.

## Next UI work

Replace placeholder controls with typed editor commands and project state. Add timeline horizontal viewport, scrubbing, snapping, track selection, reorder, trim handles, keyframe lanes and gesture arbitration without coupling view layout to engine implementation.
