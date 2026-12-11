# Mobile Build and Release Workflows

**Workflow:** [`.github/workflows/mobile-release.yml`](../.github/workflows/mobile-release.yml)  
**Trigger:** Manual only (`workflow_dispatch`). There are no push, pull-request, tag, or scheduled build triggers.

> **Important target mismatch:** The current workflow YAML still configures a signed iOS archive/export and expects Apple certificate/profile secrets. The agreed product artifact is an **unsigned iOS IPA** plus a **signed Android APK**. Do not treat the iOS signing instructions below as the final design or run a production release until the workflow is changed to build/package the iOS app without Apple signing. The unsigned IPA is a packaging artifact for later signing; it is not directly installable until signed.

## Release behavior

One run builds both platforms in parallel:
- iOS (target): build the generated Xcode project with code signing disabled, package the resulting app bundle into an unsigned `.ipa`, and retain build diagnostics. The current YAML has not yet been converted to this target.
- Android: run the selected Gradle release task, align and sign each APK with the supplied release keystore, then verify its signature.
- Packaging: collect both platforms, create `Astra-Mobile-<tag>.zip`, calculate a SHA-256 checksum, and publish all outputs to one GitHub Release.

The release job runs only if both platform jobs succeed. The release tag is supplied manually. Use a new, unused tag for each release.

## Current repository limitation

The repository currently contains project documentation but no Gradle wrapper, Android app module, Xcode project/workspace, or iOS app scheme. The workflow deliberately fails with a clear preflight error until these are committed. This is automation scaffolding, not evidence that Astra currently builds or that an IPA/APK has been produced.

The Android task defaults to `:app:assembleRelease`; change the manual `android_task` input if the actual application module uses another task. The iOS scheme can be supplied through `ios_scheme`; leaving it blank works only when exactly one scheme is available in the selected workspace/project. If both a workspace and project are present, the workflow prefers the workspace.

## Required repository Actions secrets

Configure these in **Settings → Secrets and variables → Actions**:

| Secret | Purpose |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded Android release keystore |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Signing key alias |
| `ANDROID_KEY_PASSWORD` | Signing key password |

Generate base64 values locally without committing the source files:

```sh
base64 < release.keystore
```

Use a dedicated release keystore and protect backups. Never put signing material in the repository, workflow YAML, artifacts, or logs. Rotate credentials if they are exposed.

## Android project integration

The workflow invokes Gradle to produce release APKs, then signs the APK outputs using Android SDK `zipalign` and `apksigner`. The release task must produce APKs under a Gradle `build/outputs/apk/**` directory. Do not configure Gradle to publish unsigned artifacts as a final release; the workflow's final APK signature is verified before upload.

For reproducible release builds, pin the Gradle wrapper and Android Gradle Plugin versions, set application ID/version/version code, enable R8 only after validating keep rules, and retain mapping files as a separate protected build artifact if needed.

## iOS project integration

The agreed target is an unsigned IPA. The workflow should build the generated Xcode project with code signing disabled, locate the built `.app`, create a `Payload/` directory, place the app bundle inside it, and zip that directory as an `.ipa`. This path must not install or require Apple distribution certificates, provisioning profiles, or a Team ID.

The current workflow YAML still uses the previous signed-export path. Convert and validate it against the actual generated Xcode project before considering the release pipeline ready. An unsigned IPA must be signed later with an appropriate distribution or sideloading identity before installation. If app extensions are introduced, verify their packaging and later signing requirements as part of that work.

## Manual run

1. Open the repository's **Actions** tab.
2. Select **Mobile Release (iOS + Android)**.
3. Select **Run workflow** on the intended source branch.
4. Enter a unique release tag such as `v0.1.0`.
5. Choose whether the GitHub Release is a prerelease.
6. Supply the Xcode scheme if auto-selection is ambiguous.
7. Confirm the Android Gradle task and iOS export method.
8. Start the workflow and inspect both platform jobs.
9. Download the combined ZIP or individual APK/IPA assets from the single GitHub Release.

A failed platform job prevents the combined release from being published. Fix the failure and rerun the workflow; do not manually publish a partial package under the same release tag.

## Verification checklist before public distribution

- [ ] Build both platforms from a clean checkout.
- [ ] Verify APK signatures with `apksigner verify`.
- [ ] Install APK on supported Android hardware.
- [ ] Verify unsigned IPA packaging and inspect the embedded app bundle.
- [ ] Sign the IPA through the intended downstream distribution/sideloading process and validate installation.
- [ ] Validate app launch, permissions, media import, project save/open, preview, and export.
- [ ] Confirm version/build numbers and release notes.
- [ ] Confirm model/effect/media licensing and dependency notices.
- [ ] Verify combined ZIP contents and SHA-256 checksum.
