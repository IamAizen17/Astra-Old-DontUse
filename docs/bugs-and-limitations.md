# Bugs and Limitations

This is the authoritative defect and known-limitation ledger. Do not delete historical defects after fixing them. Move verified fixes to **Patched** with root cause, change, commit, and regression evidence.

## Status definitions

- **Open:** Reproduced or confirmed; no verified fix.
- **Investigating:** Evidence is being collected; root cause may be unknown.
- **Blocked:** Cannot proceed because of a specific external or technical dependency.
- **Patched:** Fix implemented and verified by relevant checks.
- **Known limitation:** Current product or platform constraint, not necessarily a defect.

## Entry template

### BUG-XXXX: Short title

- **Status:** Open / Investigating / Blocked
- **Severity:** Critical / High / Medium / Low
- **Affected version/commit:**
- **Platform/device:**
- **First observed:**
- **Reproducibility:** Always / Intermittent / Unknown
- **Environment:**
- **Symptoms:**
- **Steps to reproduce:**
- **Expected:**
- **Actual:**
- **Evidence:** Logs, crash report, test, screenshot, trace, sample project.
- **Root cause:** Confirmed cause only. If unknown, say unknown.
- **Possible causes:** Ranked hypotheses, each labeled unconfirmed.
- **Fix plan:**
- **Regression coverage:**
- **Workaround:**
- **Related files/issues:**

### Patched record fields

- **Verified fix:**
- **Actual root cause:**
- **Files/components changed:**
- **Commit/PR:**
- **Tests and exact results:**
- **Platforms/devices verified:**
- **Residual limitations:**

## Open bugs

No confirmed application-runtime defects are currently recorded. The initial UI has not yet been exercised on physical devices. CI/build integration defects found during the first pipeline runs are recorded below.

## CI and build defects

### BUG-CI-0001: Android SDK setup requested removed tools package

- **Status:** Patched
- **Severity:** Medium
- **Affected version/commit:** Initial mobile CI workflow; fixed in `efe37de2ad027736e9e22a2a3d76a133b123e8c9`
- **Platform/device:** GitHub-hosted Ubuntu runner
- **First observed:** 11 December 2026
- **Symptoms:** `android-actions/setup-android@v3` failed before Gradle execution.
- **Evidence:** Runner log showed `sdkmanager tools` followed by `Failed to find package 'tools'`.
- **Actual root cause:** Workflow inherited the action's legacy default package list, which includes the removed `tools` SDK package.
- **Verified fix:** Explicitly install `platform-tools`, `platforms;android-36`, and `build-tools;36.0.0`.
- **Commit:** `efe37de2ad027736e9e22a2a3d76a133b123e8c9`
- **Tests and exact results:** Subsequent Android CI run passed the SDK setup step and proceeded to Gradle.
- **Residual limitations:** None known for the pinned Android SDK package set.

### BUG-CI-0002: Kotlin JVM target used deprecated String DSL

- **Status:** Patched
- **Severity:** Medium
- **Affected version/commit:** Initial app module Gradle scripts; fixed in `6e701023ff5ed15a763f62edc0b5fd6a98221db3` and `990cafa10cf037d33f7fa6abe2edee1713ad7760`
- **Platform/device:** Android Gradle build on GitHub-hosted Ubuntu
- **First observed:** 11 December 2026
- **Symptoms:** Gradle Kotlin DSL compilation failed at `androidApp/build.gradle.kts:47`.
- **Evidence:** Compiler reported `Using 'jvmTarget: String' is an error. Please migrate to the compilerOptions DSL.`
- **Actual root cause:** Kotlin 2.3.21 treats the legacy `kotlinOptions.jvmTarget` setter as an error.
- **Verified fix:** Use `compilerOptions { jvmTarget.set(JvmTarget.JVM_17) }` in the Android application and KMP Android target.
- **Commits:** `6e701023ff5ed15a763f62edc0b5fd6a98221db3`, `990cafa10cf037d33f7fa6abe2edee1713ad7760`
- **Tests and exact results:** Android CI completed `:composeApp:testDebugUnitTest` and `:androidApp:assembleDebug` successfully on commit `9a49e7e76b7b4939e9f33149b87e15503ba53d3a`.
- **Residual limitations:** Final latest-revision validation and release signing test remain in progress.

### BUG-CI-0004: KeyboardOptions imported from the wrong Compose package

- **Status:** Patched
- **Severity:** Low
- **Affected version/commit:** Initial numeric keyboard refinement; fixed in `2fd6373ccab6b49ef73a2ff5a9a64eb264deab63`
- **Platform/device:** Shared Compose UI compiled for Android
- **First observed:** 11 December 2026
- **Symptoms:** Shared UI compilation failed with unresolved reference to `KeyboardOptions`.
- **Evidence:** CI compiler errors at `NewCompositionScreen.kt:17` and `NewCompositionScreen.kt:138`.
- **Actual root cause:** `KeyboardOptions` is provided by `androidx.compose.foundation.text`, not `androidx.compose.ui.text.input` in the selected Compose API.
- **Verified fix:** Import `androidx.compose.foundation.text.KeyboardOptions`; keep `KeyboardType` imported from `androidx.compose.ui.text.input`.
- **Commit:** `2fd6373ccab6b49ef73a2ff5a9a64eb264deab63`
- **Tests and exact results:** Subsequent Android CI run passed `:composeApp:testDebugUnitTest` and `:androidApp:assembleDebug` on commit `2fd6373ccab6b49ef73a2ff5a9a64eb264deab63`.
- **Residual limitations:** None known for text/numeric keyboard selection.

### BUG-CI-0003: XcodeGen output path was passed as a project bundle

- **Status:** Investigating
- **Severity:** Medium
- **Affected version/commit:** Initial iOS CI workflow; candidate fix in `59435cc6df7adc1ec6a704e46c53c580805b7c8f`
- **Platform/device:** GitHub-hosted macOS runner
- **First observed:** 11 December 2026
- **Symptoms:** XcodeGen failed while generating the project.
- **Evidence:** Error attempted to write `iosApp/Astra.xcodeproj/Astra.xcodeproj` and reported a missing temporary XcodeGen file.
- **Root cause:** The `--project` option is an output directory, but the workflow passed the `.xcodeproj` bundle path.
- **Fix candidate:** Pass `--project iosApp` so XcodeGen creates `iosApp/Astra.xcodeproj`.
- **Verification required:** A macOS CI job must successfully generate the project and compile the iOS app.

## Investigations and architecture risks

### RISK-0001: Cross-backend shader semantic differences

- **Status:** Investigating
- **Severity:** High
- **Affected areas:** Metal, Vulkan, Android OpenGL ES, effect packages
- **Symptoms/risk:** A shader that compiles for one backend may use resource bindings, memory models, precision, or features unavailable on another.
- **Possible causes:** Vulkan-specific GLSL constructs, unsupported SPIR-V capabilities, mismatched texture formats, precision differences, or translation limitations.
- **Mitigation:** Define a strict portable shader subset, validate each target, run backend conformance tests, and allow explicit native variants.
- **Verification required:** Same effect fixtures compiled and compared on all advertised backends.

### RISK-0002: Mobile memory pressure

- **Status:** Investigating
- **Severity:** High
- **Affected areas:** frame cache, decoded media, GPU textures, AI models, export
- **Symptoms/risk:** App termination, dropped frames, allocation failure, or long stalls on low-memory devices.
- **Possible causes:** Unbounded caches, duplicated pixel buffers, oversized intermediate targets, concurrent model residency, and retained GPU resources.
- **Mitigation:** Bounded pools, deadline scheduling, cancellation, memory-pressure callbacks, proxy media, on-demand AI model loading, and device-specific quality profiles.
- **Verification required:** Long-session stress tests on representative physical devices, including the 4 GB low-end baseline.

### RISK-0003: Preview/export divergence

- **Status:** Investigating
- **Severity:** High
- **Affected areas:** render graph, color management, temporal effects, media timestamps
- **Symptoms/risk:** Export differs from preview in order, frame timing, color, alpha, effects, or source selection.
- **Possible causes:** Separate composition evaluators, preview-only shortcuts, proxy/original mismatch, timestamp rounding, and backend-specific behavior.
- **Mitigation:** Shared composition semantics, deterministic frame evaluation, golden-frame tests, and explicit export-quality policy.
- **Verification required:** Automated frame-by-frame comparison across preview and export for representative projects.

## Known limitations

### LIMIT-0001: Native editing engine and persistence are not implemented

- **Status:** Known limitation
- **Scope:** Native engine, project storage, media, rendering, and editing operations
- **Description:** The repository now contains an initial modular Compose UI, Android app target, generated-project iOS target specification, and build workflows. The C++ engine, persistent project repository, media import, frame rendering, preview playback, timeline editing, effects, and export are not implemented. The UI must continue to label these capabilities as unavailable until real implementations and tests exist.
- **Next action:** Complete the mobile app-shell build proof, then implement the native engine and application use-case contracts.

### LIMIT-0002: Aether Rendering reuse not yet audited

- **Status:** Known limitation
- **Scope:** Rendering subsystem
- **Description:** A separate repository/project called Aether Rendering was mentioned, but its exact repository identity and source tree have not yet been confirmed in the accessible repository inventory. Existing Aether_Editor source is a separate potential reference.
- **Next action:** Confirm source location and access, inspect code/dependencies/licenses/tests, and populate `docs/rendering-reuse.md`. Do not claim code was reused until migrated and tested.

## Patched

- BUG-CI-0001 and BUG-CI-0002 are recorded above with confirmed root causes and passing Android CI evidence. Keep their records intact; move entries here only if the ledger's status organization is later normalized.


### BUG-CI-0005: Shared timeline failed to import verticalScroll

- **Status:** Investigating
- **Severity:** Medium
- **Affected version/commit:** UI redesign commits before `62635d5591f8530557f2eb714610b2dcc2d9898c`
- **Platform/device:** Android and iOS shared Kotlin compilation
- **First observed:** 11 December 2026
- **Symptoms:** Both platform compilation jobs failed in `EditorPanels.kt` with an unresolved reference to `verticalScroll`.
- **Evidence:** Android job `48851175729` reported `EditorPanels.kt:114:56 Unresolved reference 'verticalScroll'`. The paired iOS job exited with Xcode code 65 and reported the same unresolved reference in `compileKotlinIosArm64`.
- **Actual root cause:** The timeline layer list called the Compose Foundation `verticalScroll` modifier without importing `androidx.compose.foundation.verticalScroll`.
- **Fix:** Add the missing Compose Foundation import. The import is present in the current source.
- **Verification:** Android unit tests, debug APK, release APK and `apksigner` checks passed on run `48851829844` / commit `0191b92285c78d00fe0721794c82490ac37c627e`. iOS compilation and IPA packaging on that run were still pending at the time of this update. Latest UI/inspector commits are queued for cross-platform validation.
- **Residual limitations:** Do not mark fully verified until the latest iOS framework/app build and unsigned IPA packaging complete.


### BUG-CI-0006: iOS asset catalog rejects generated AppIcon

- **Status:** Investigating
- **Severity:** High
- **Affected version/commit:** `54e57ef08defdbef09573caf01eff4614f11cdb1`
- **Platform/device:** iOS device build on macOS 15 / Xcode 16.4
- **First observed:** 11 December 2026
- **Reproducibility:** Confirmed on consecutive iOS validation runs.
- **Symptoms:** Xcode exits with code 65 while compiling the AppIcon asset catalog.
- **Evidence:** Workflow run `48863340622`, job `150260071569`: `AppIcon.png is 967x1024 but should be 1024x1024`; `AstraIconSource.png` is an unassigned child; actool reports `The app icon set named "AppIcon" did not have any applicable content.`
- **Actual root cause:** The XcodeGen pre-build script's crop/resize command did not reliably produce the required square image, and the original source image was stored inside the compiled AppIcon asset set without being declared in Contents.json.
- **Fix applied:** Centralize icon generation in `scripts/ios/prepare-app-icon.sh`; resize to a deterministic 1024x1024 PNG and assert both dimensions before compilation. Move the original source image to `docs/branding/AstraIconSource.png`, outside the asset catalog. Invoke the same script from the XcodeGen pre-build phase and both CI/release workflows.
- **Regression coverage:** The preparation script validates output existence and exact dimensions; macOS CI runs it before XcodeGen and Xcode compilation.
- **Verification:** Pending a fresh macOS run on the corrected commit. Do not mark patched until asset catalog compilation and unsigned IPA packaging both pass.
- **Related files:** `scripts/ios/prepare-app-icon.sh`, `iosApp/project.yml`, `.github/workflows/mobile-ci.yml`, `.github/workflows/mobile-release.yml`, `iosApp/iosApp/Assets.xcassets/AppIcon.appiconset/Contents.json`.


### BUG-CI-0007: Compose Multiplatform 1.11.1 iOS framework requires iOS 26 SDK at link time

- **Status:** Investigating
- **Severity:** High
- **Affected version/commit:** `b37d0cb9dca2fb7cdd6b71977f4ef3f6a01a825d`
- **Platform/device:** iOS device build on GitHub-hosted macOS 15 / Xcode 16.4
- **First observed:** 11 December 2026
- **Reproducibility:** Confirmed on the latest iOS validation run.
- **Symptoms:** Kotlin/Compose framework compilation and Xcode project generation complete, but the final Astra app link fails with undefined Objective-C class symbol `_OBJC_CLASS_$_UIViewLayoutRegion`.
- **Evidence:** Workflow run `48872626804`, job `150293107758`; runner selected Xcode 16.4 with iOS 18.5 SDK. The unresolved symbol originates from `CMPLayoutRegion.o` in ComposeApp.
- **Actual root cause:** Compose Multiplatform 1.11.1's UIKit integration references `UIViewLayoutRegion`, an iOS 26 SDK symbol. The macOS 15 runner defaults to Xcode 16.4 / iOS 18.5 SDK, which cannot resolve it at link time. This is a toolchain/SDK mismatch, not a Swift source or AppIcon error. The app's iOS 16 deployment target remains a separate runtime-availability contract and is not raised by this fix.
- **Fix applied:** Both mobile CI and manual release workflows now explicitly select an installed Xcode 26 toolchain and fail early with an actionable message if no Xcode 26 installation is available. The project deployment target remains iOS 16.0.
- **Regression coverage:** The workflows print the selected Xcode version and require an iPhoneOS SDK before project generation/build.
- **Verification:** Pending a fresh macOS CI build and unsigned IPA packaging on the corrected workflow.
- **Related files:** `.github/workflows/mobile-ci.yml`, `.github/workflows/mobile-release.yml`, `gradle/libs.versions.toml`, `iosApp/project.yml`.
