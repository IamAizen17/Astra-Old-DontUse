# Product Foundation

## Product

Luma - Video Editor is an iOS-only mobile video and motion-graphics editor. The product target is an editor-first workspace. The current app shell includes Home, Projects, AI, and Settings navigation, but these pages are scaffolding around the editor foundation; the production editor remains the priority.

## Platform contract

- iOS 16 minimum deployment target.
- iPhone and iPad.
- Native SwiftUI application.
- UIKit may be introduced for timeline gesture arbitration or other interactions that require lower-level control.
- No Android or web targets. No cross-platform UI framework.

## Device baseline

Design memory, preview resolution and concurrency around the weakest supported iOS 16 devices, including A11-class hardware with 2-3 GB RAM. Device capability tiers may adjust preview resolution, cache budgets and background concurrency, but must not change project semantics or final export quality.

## Product principles

1. Editor-first development.
2. Non-destructive, reversible editing operations.
3. Predictable timeline coordinates and gesture ownership.
4. Bounded memory and allocation-free hot paths where practical.
5. Native Apple media and graphics APIs first.
6. C++ engine remains independent of SwiftUI presentation.
7. UI must not claim that import, playback, effects or export works until implemented.

## Current implementation status

The current editor screen is a local-state visual scaffold. It does not yet connect to media decode, Metal rendering, audio playback, project package persistence, or export. The visible Home/Projects library currently stores project metadata in UserDefaults and is not integrated with the engine package model.

## Initial editor UI scope

Project header, preview surface, transport, timeline, layer selection and add-layer sheet. Build the full editor only after project persistence, media import/decode, composition evaluation, preview, playback, and export services have working contracts and tests.
