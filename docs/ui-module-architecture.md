# UI Module Architecture

**Status:** Initial modular Compose UI foundation implemented; CI verification is in progress. This document describes current boundaries, not native engine functionality.

## Module map

The shared UI lives in `composeApp/src/commonMain/kotlin/com/toxxictech/astra/ui`.

| Package / file | Responsibility | Must not own |
|---|---|---|
| `AstraApp.kt` | Root navigation and composition-scoped UI state | Rendering, persistence, media decoding |
| `model/` | Immutable UI-facing models and pure validation | Platform framework objects or renderer handles |
| `theme/` | Color, spacing, corner-radius and type-scale tokens plus Material theme | Screen-specific styling decisions |
| `components/` | Reusable page scaffold, buttons, cards, headings, composition viewer, transport, layer picker, timeline ruler and layer rows | Feature navigation or project mutation |
| `screens/` | Home, new-composition and editor presentation | Direct database/native engine access |
| `commonTest/` | Platform-independent validation and model tests | UI rendering or device-specific assumptions |

Platform entry points are deliberately thin:
- Android: `androidApp` launches `AstraApp()` through a `ComponentActivity`.
- iOS: `iosApp` hosts the Kotlin `MainViewController()` inside a SwiftUI `UIViewControllerRepresentable`.
- Shared screens and models remain in `commonMain`; platform-only APIs must stay in platform source sets or adapters.

## Current UI slice

Implemented in the initial foundation:
- Dark neutral Astra theme with centralized color tokens.
- Reusable `AstraPage`, `SurfaceCard`, `SectionHeading`, and `AstraButton` components.
- Home empty state and new-composition entry.
- New-composition form with 16:9, 9:16, 4:5, 1:1, 4:3, and Custom dimensions.
- Field validation for name, dimensions, integer FPS and duration.
- Editor shell with composition viewer placeholder, layer creation, layer selection, and timeline rows.
- Explicit disabled preview state until the native preview engine exists.
- The current add-layer picker exposes only text, shape, and solid entries. Footage/audio layers wait for media import; adjustment layers wait for the effect/render pipeline.
- The Home recent-project card represents only the current in-memory session. It explicitly states that the composition is not persisted.

This is an interactive UI foundation, not a complete editor. It does not yet persist projects, import media, render frames, play video, edit transforms/keyframes, execute effects, or export media. Those controls are not advertised as working.

## State ownership

For the current prototype:
- `AstraApp` owns the route, current session composition settings, whether a session composition exists, layer list and selected layer ID. Home can reopen the current in-memory composition after leaving the editor.
- Screens receive immutable values and callbacks.
- Screen-local ephemeral state (for example, whether the add-layer strip is open) stays inside that screen.
- Pure validation lives outside Composables and is unit-testable.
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
- Do not couple shared UI code to Android Views, UIKit, SwiftUI, Metal, Vulkan, JNI, or Objective-C++.
- Keep phone and tablet behavior responsive to available window size rather than model-name checks.
- Preserve keyboard, pointer, accessibility, and touch alternatives when adding gestures.

## Build and test boundaries

- Android app module: `androidApp`.
- Shared Compose library: `composeApp`.
- Android common/unit test target: `:composeApp:testDebugUnitTest`.
- Android debug build: `:androidApp:assembleDebug`.
- iOS app project is generated from `iosApp/project.yml` using XcodeGen.
- The iOS target consumes the static `ComposeApp` framework built by the Kotlin Multiplatform Xcode integration task.

The CI workflow is the source of truth for clean-run validation. Do not mark platform builds verified from a successful Gradle configuration or a generated Xcode project alone.
