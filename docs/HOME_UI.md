# Luma Home, Projects, AI and Settings

## Shared app shell
- Home is the initial launch destination.
- Centered uppercase page titles: LUMA - HOME, LUMA - PROJECTS, LUMA - AI and LUMA - SETTINGS.
- Five equally sized dock slots on the main navigation: Home, Project, centered Create, AI and Settings.
- The dock is width-constrained for iPad and expands across the safe area on iPhone.
- Project multi-select replaces the dock with Export, Duplicate and Delete actions. Export is enabled only for one selected project.

## Home
- Animated welcome banner.
- Projects heading and View Other Projects navigation.
- Up to three latest projects, showing name and resolution.
- Tapping a project opens the editor.

## Projects
- Import .lumapjf and JSON project metadata files.
- Search by project name or tag.
- Sort by name, recently updated, oldest updated, favourites or pinned.
- Each row shows name, aspect ratio, resolution, frame rate and stored metadata size.
- Per-project actions: select, pin, favourite, tags, export, rename, duplicate and dangerous delete.
- Long-press enters multi-select. Select All and Delete All are available in selection mode.

## Project format boundary
The current .lumapjf format is a JSON-encoded project metadata document. It preserves project identity, name, composition ratio, resolution, frame rate, pin/favourite state, tags and last-updated timestamp. It does not yet contain a composition graph, media references or embedded media. Both export choices therefore currently produce metadata-only files; media packaging must wait for the media/project-document engine.

## New composition
- Compact medium/large sheet with explicit close control.
- Project name, aspect ratio presets, custom ratio inputs and live visual ratio preview.
- Resolution presets: 480p, 720p, 1080p, 2K and 4K.
- Frame rates: 24, 25, 30, 50, 60 and 120 FPS.
- Backdrop colour is clearly marked as a later editor-preview feature.
- Composition defaults read from Settings.

## Settings
- Language preference (English/Spanish), touch-indicator preference and theme selection.
- Luma Default, Light, Dark, AMOLED, Eye Protection and Custom accent colour.
- Default project ratio, resolution and frame rate.
- Project metadata backup and restore.
- Cache-directory cleanup, storage summary and device information.
- Open-source licenses, Discord, bug report, social links, privacy link and version display.

## Remaining engine-dependent work
- Media-aware .lumapjf packaging and project document persistence.
- Actual touch visualization overlay.
- Render stress test and detailed storage accounting.
- Cache invalidation tied to the future preview/render pipeline.
- Verified simulator screenshots on portrait, landscape and iPad.
