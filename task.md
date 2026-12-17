# Luma Project Tasks

Updated: 2026-12-17

Status legend: `[x]` implemented in source; `[ ]` not complete. A checked implementation item is not considered verified until its required CI job passes.

## Build and release
- [x] Add a manually triggered unsigned iOS IPA workflow.
- [x] Set IPA artifact retention to 7 days by default.
- [x] Keep artifact retention selectable (7, 14, 30, 90 days).
- [x] Validate the generated archive app and IPA ZIP structure in the workflow.
- [ ] Verify the dedicated IPA workflow completes successfully on GitHub Actions.
- [x] Trigger unsigned IPA packaging automatically on pushes to main.
- [ ] Add a separately configured signed distribution workflow when Apple signing credentials and provisioning profiles are available.
- [ ] Verify the full CI sequence: unit tests, simulator build, device build, and IPA packaging.
- [x] Work around the macOS 15 CoreSimulator service initialization issue before runtime discovery; pin missing runtime installation to iOS 18.5 for Xcode 16.4.

## Build and test fixes
- [x] Fix `LumaProjectDocument` FileDocument conformance by returning the generated `FileWrapper`.
- [ ] Confirm the FileDocument fix passes the iOS Simulator test build.
- [x] Install an iOS Simulator runtime and select an available iPhone dynamically in CI.
- [ ] Add regression coverage for project document import/export and malformed project files.
- [ ] Keep the test suite independent of simulator-only assumptions where possible.

## Localization
- [x] Add English and Spanish Localizable.strings resources.
- [x] Connect the selected language preference to SwiftUI's environment locale.
- [x] Normalize legacy stored language values (`English` / `Español`) to stable language codes.
- [x] Add tests for language-code normalization.
- [ ] Audit every remaining user-facing string in all pages, menus, alerts, accessibility labels, and editor controls. The editor's first translation batch is included; full coverage remains open.
- [ ] Add plural-aware and formatted localized messages where needed.
- [ ] Verify layout at longer translated string lengths and right-to-left readiness.
- [ ] Add more languages only after translation review.

## App shell and pages
- [x] Launch into Home and provide Home, Projects, Create, AI, and Settings dock destinations.
- [x] Add Home latest-projects section and project creation entry points.
- [x] Add project search, sorting, selection, and metadata actions.
- [x] Add Settings sections and persistent preferences.
- [ ] Complete visual QA on iPhone and iPad in portrait and landscape.
- [ ] Implement touch visualization rather than only persisting its preference.
- [ ] Implement accurate recursive storage accounting and engine-backed stress testing.
- [ ] Complete project media packaging and full composition serialization for `.lumapjf`.

## Editor and engine
- [ ] Reconcile the editor UI against the supplied reference images before claiming pixel-level fidelity.
- [ ] Define and document stable engine/UI interfaces before connecting editor controls.
- [ ] Implement composition persistence, media references, and export/render pipeline.
- [ ] Add editor interaction, rendering, and project-recovery tests.

## Documentation and engineering
- [x] Add this task tracker.
- [x] Add repository agent instructions in `AGENT.md`.
- [x] Fix editor back navigation so it dismisses the workspace.
- [x] Remove a forced unwrap from project export filtering.
- [x] Remove the invalid XcodeGen target-level resources key; localized resources are discovered recursively under the app source directory.
- [x] Correct CI documentation for simulator runtime provisioning and unsigned IPA output.
- [ ] Keep this tracker updated in every implementation task.
