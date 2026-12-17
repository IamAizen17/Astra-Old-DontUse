# Product Foundation

## Product

Luma - Video Editor is an iOS-only mobile video and motion-graphics editor. The first deliverable is the editor workspace, not a home dashboard.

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

## Initial UI scope

Project header, preview surface, transport, timeline, layer selection and add-layer sheet. Home, project browser, asset browser and settings hub are deferred.
