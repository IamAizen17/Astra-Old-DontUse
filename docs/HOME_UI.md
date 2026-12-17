# Home and App Shell

## Shared navigation
- The first launch route is Home.
- The global title is centered and uses uppercase page labels: `LUMA - HOME`, `LUMA - PROJECTS`, `LUMA - AI`, and `LUMA - SETTINGS`.
- The bottom dock has five equally sized positions: Home, Projects, Create, AI, Settings. Create occupies the exact center slot.
- The dock is width-constrained on iPad and expands across the available safe-area width on iPhone.

## Home
- Animated welcome banner.
- Projects heading and View Other Projects action.
- Up to three most recently updated project summaries.
- Each summary shows project name and resolution and opens its editor.

## New composition
- Compact medium/large sheet with an explicit close control.
- Project name, aspect-ratio presets, custom ratio inputs and live ratio preview.
- Resolution presets: 480p, 720p, 1080p, 2K and 4K.
- Frame-rate presets: 24, 25, 30, 50, 60 and 120 FPS.
- Preview backdrop colour is shown as a future setting and is not editable yet.
- Project metadata is currently persisted locally in UserDefaults. This is not yet a .lumapjf project document and does not package media.

## Follow-up implementation
- Implement .lumapjf import/export and project document storage.
- Complete the Projects list, search, sorting, project actions and multi-select.
- Replace Settings and AI landing scaffolds with their full page behavior.
- Verify layout with simulator screenshots on portrait, landscape and iPad size classes.
