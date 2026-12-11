# UI Module Architecture

**Status:** Initial modular Compose UI foundation expanded with the Astra brand system and the first mobile navigation redesign. This document describes current boundaries, not native engine functionality.

## Module map

The shared UI lives in `composeApp/src/commonMain/kotlin/com/toxxictech/astra/ui`.

| Package / file | Responsibility | Must not own |
|---|---|---|
| `AstraApp.kt` | Root navigation and composition-scoped UI state | Rendering, persistence, media decoding |
| `model/` | Immutable UI-facing models and pure validation | Platform framework objects or renderer handles |
| `theme/` | Brand colors, spacing, corner-radius and type-scale tokens plus Material theme | Screen-specific styling decisions |
| `components/` | Reusable page scaffold, buttons, cards, headings, bottom navigation, status labels, viewer, transport, layer picker and timeline | Feature navigation or project mutation |
| `screens/` | Home, Projects, Assets, Settings, New Composition and Editor presentation | Direct database/native engine access |
| `commonTest/` | Platform-independent validation and model tests | UI rendering or device-specific assumptions |

Platform entry points are deliberately thin:
- Android: `androidApp` launches `AstraApp()` through a `ComponentActivity`.
- iOS: `iosApp` hosts the Kotlin `MainViewController()` inside a SwiftUI `UIViewControllerRepresentable`.
- Shared screens and models remain in `commonMain`; platform-only APIs must stay in platform source sets or adapters.

## Brand system

The app icon and brand sheet are maintained in `docs/`:
- `22E12A00-8656-452E-8E18-FDB2A6EC5452.png` is the Astra app mark used as the launcher icon source.
- `A4C82807-01A7-4814-B943-F1E634CBDFD5.png` is the brand sheet and reference for the wordmark, icon variants and palette.

The shared theme uses the brand's near-black base and restrained violet accent. The logo's glow is not reproduced as a persistent UI effect; violet is reserved for selection, primary actions and active states.

## Current UI slice

Implemented in the initial foundation and this UI pass:
- Shared near-black Astra theme with centralized brand color, spacing and typography tokens.
- Reusable page scaffold, outlined/primary buttons, bordered cards, section headings, status labels and Home/Projects/Assets/Settings bottom navigation.
- Home overview with a session-only recent composition card and an intentional empty state.
- Dedicated Projects destination with session-scoped search, open/create actions, and explicit in-memory/not-saved states.
- Assets and Settings overview screens that accurately report which native services are not connected.
- New-composition form with format presets, dimensions, frame rate, duration and validation.
- Responsive Editor shell with a composition viewer placeholder, explicit preview-unavailable state, root composition row, layer creation/selection, time ruler and a functional basic layer-name inspector.
- The add-layer picker exposes only text, shape and solid entries. Footage/audio layers wait for media import; adjustment layers wait for the effect/render pipeline.
- The Home recent-project card represents only the current in-memory session. It explicitly states that the composition is not persisted.

This is an interactive UI foundation, not a complete editor. It does not yet persist projects, import media, render frames, play video, edit transforms/keyframes, execute effects, or export media. Those controls are not advertised as working.

## State ownership

For the current prototype:
- `AstraApp` owns the route, current session composition settings, whether a session composition exists, layer list and selected layer ID. Home can reopen the current in-memory composition after leaving the editor.
- Screens receive immutable values and callbacks. Basic layer renaming is applied through the root UI state and never writes directly to a project database.
- Screen-local ephemeral state (for example, Projects search text or whether the add-layer strip is open) stays inside that screen.
- IDs are currently session-local prototype identifiers. Replace them with engine/project IDs when the project model is implemented.

When persistence and engine contracts are introduced:
1. Add a project/session repository and typed application use cases.
2. Expose immutable UI state from a lifecycle-aware state holder.
3. Route user intent through commands/use cases, not direct renderer or database calls from Composables.
4. Use stable project/layer identifiers and transaction/undo boundaries.
5. Keep preview frames and GPU resources outside serializable UI models.
6. Add explicit loading, empty, unavailable, error, and cancellation states.

## Component extension rules

- Add reusable visual primitives to `components/`; keep screen-specific composition in `screens/`.
- Add design tokens to `theme/`; avoid new hard-coded brand colors in screens.
- Use typed models and pure validation for domain-independent input constraints.
- Every interactive control must have a real callback. If a backend is unavailable, render a disabled state with a clear reason.
- Do not couple shared UI code to Android Views, Android-specific APIs, UIKit, SwiftUI, Metal, Vulkan, JNI, or Objective-C++.
- Keep phone and tablet behavior responsive to available window size rather than model-name checks.
- Preserve keyboard, pointer, accessibility, and touch alternatives when adding gestures.

## Build and test boundaries

- Android app module: `androidApp`.
- Shared Compose library: `composeApp`.
- Android common/unit test target: `:composeApp:testDebugUnitTest`.
- Android debug build: `:androidApp:assembleDebug`.
- iOS app project is generated from `iosApp/project.yml` using XcodeGen.
- The iOS target consumes the static `ComposeApp` framework built by the Kotlin Multiplatform Xcode integration task.
- Android launcher icon uses the source mark from `docs/` as an adaptive icon foreground.
- The iOS AppIcon asset is generated from the same source PNG by the Xcode pre-build script using macOS `sips`; this keeps one artwork source for both platforms.

## Verification boundary

On CI run `48872626804` / commit `b37d0cb9dca2fb7cdd6b71977f4ef3f6a01a825d`, Android common unit tests, debug APK assembly, release APK assembly with an ephemeral CI keystore, and `apksigner verify` for both APKs passed. On the same run, iOS XcodeGen project generation and AppIcon validation passed, but final app linking failed because the runner selected Xcode 16.4 / iOS 18.5 SDK while Compose Multiplatform 1.11.1 references the iOS 26 `UIViewLayoutRegion` symbol. Both CI and release workflows now explicitly select Xcode 26. Re-run macOS CI to verify framework linking and unsigned IPA packaging. Physical-device visual review is still required.
