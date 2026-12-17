# AGENT.md

## Project identity and platform
- Product: Luma - Video Editor.
- This repository is the iOS/iPadOS application. Do not introduce Android or web targets unless explicitly requested.
- Minimum deployment target: iOS 16.0.
- Primary UI stack: SwiftUI. Native platform APIs are preferred.
- The rendering/editing engine is a separate subsystem under `Sources/LumaEditor/Engine`.

## Repository structure
- `Sources/LumaEditor/AppShellView.swift`: app navigation and global presentation.
- `Sources/LumaEditor/Pages/Home`: Home UI and project metadata store.
- `Sources/LumaEditor/Pages/Projects`: project library UI.
- `Sources/LumaEditor/Pages/Settings`: preferences, backup, and support UI.
- `Sources/LumaEditor/Pages/Editor`: editor presentation layer.
- `Sources/LumaEditor/Engine`: engine bridge and native engine implementation.
- `Sources/LumaEditor/Resources`: localized resources.
- `Tests/LumaTests`: XCTest coverage.
- `docs`: architecture, UI, build, and planning documentation.

## Engineering rules
1. Inspect the current implementation, project configuration, tests, and latest CI results before changing code.
2. Preserve existing behavior and public interfaces unless the task explicitly requires a change.
3. Keep each page in its own folder. Keep engine implementation separate from SwiftUI presentation.
4. Do not replace working engine APIs with mock implementations or UI-only placeholders.
5. Do not claim a feature works when it is only a stored preference, placeholder, or metadata-only implementation.
6. Use stable localization keys and localized resources. Never build user-facing sentences by concatenating translated fragments.
7. Store language preferences as BCP-47-compatible language codes (for example `en`, `es`), and apply the selected locale at the app root.
8. Keep project serialization backward-compatible. Validate imported data and report actionable errors.
9. Avoid destructive operations without explicit confirmation. Never delete user project data as part of cache cleanup.
10. Do not add secrets, signing certificates, provisioning profiles, or credentials to the repository.

## Build and verification
- Xcode project files are generated from `project.yml` using XcodeGen.
- Minimum supported OS is iOS 16.0; avoid APIs introduced after iOS 16 unless availability is guarded.
- Use the GitHub Actions macOS workflows as the authoritative build/test environment.
- Run simulator tests before simulator/device packaging.
- The unsigned IPA workflow produces an unsigned artifact for internal packaging/testing; it is not App Store-ready and is not directly installable without signing.
- IPA artifact retention defaults to 7 days.
- After changes, inspect the resulting Git diff and workflow logs. Report exact checks and failures; do not infer success from a queued run.

## UI quality bar
- Keep the UI compact, deliberate, and usable on iPhone and iPad.
- Respect safe areas, dynamic type where practical, accessibility labels, and portrait/landscape layouts.
- Do not add decorative controls that have no working action.
- Match supplied visual references when they are available in the repository or attached to the task. Do not claim pixel-level matching when the source reference is unavailable.

## Task tracking
- Maintain `task.md` as the single active task checklist.
- Update task status when implementation or verification changes.
- Record deferred work and known limitations instead of silently treating it as complete.
