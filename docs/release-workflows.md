# Mobile Build and Release Workflows

## Workflows

- [Mobile Build Validation](../.github/workflows/mobile-ci.yml): runs on pushes to `main`, pull requests, and manual dispatch. It runs shared Android unit tests, builds a debug APK, validates the release-signing configuration with a short-lived CI-only keystore, compiles the iOS app without signing, and packages a downloadable unsigned IPA. The CI keystore is ephemeral and is never used for published releases.
- [Mobile Release](../.github/workflows/mobile-release.yml): manual dispatch only. It builds a signed Android release APK and an unsigned iOS IPA, then publishes both in one GitHub Release and one combined ZIP.

The repository intentionally uses Gradle 8.13 with Java 17. The workflows install Gradle through the setup action; a checked-in Gradle wrapper is not currently part of this repository. The Android Gradle Plugin and Kotlin/Compose versions are pinned in `gradle/libs.versions.toml`.

## Android signing

Create a dedicated Android upload/release keystore locally and store it securely. Do not commit the keystore.

The release workflow requires these repository Actions secrets:

| Secret | Purpose |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded JKS or PKCS12 keystore bytes |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Signing key alias |
| `ANDROID_KEY_PASSWORD` | Private-key password |

Example generation of a new JKS keystore:

```sh
keytool -genkeypair -v \
  -keystore astra-release.jks \
  -alias astra-release \
  -keyalg RSA -keysize 4096 -validity 10000
base64 < astra-release.jks
```

Copy the base64 output into `ANDROID_KEYSTORE_BASE64`; save the passwords and alias in their corresponding secrets. Keep at least two encrypted backups. Never print secrets in CI logs or commit them to Git.

The Android Gradle release variant is configured to consume the four Gradle properties injected by the workflow. The workflow fails before publishing if any signing secret is absent, and verifies the resulting APK using Android SDK `apksigner`.

For local release builds, supply these Gradle properties:

```sh
gradle :androidApp:assembleRelease \
  -PASTRA_ANDROID_KEYSTORE_PATH=/secure/path/astra-release.jks \
  -PASTRA_ANDROID_KEYSTORE_PASSWORD='…' \
  -PASTRA_ANDROID_KEY_ALIAS=astra-release \
  -PASTRA_ANDROID_KEY_PASSWORD='…'
```

## Unsigned iOS IPA

The iOS release job runs on the GitHub-hosted `macos-15-intel` runner and generates the Xcode project from `iosApp/project.yml` using XcodeGen, builds the app for generic iOS with:

- `CODE_SIGNING_ALLOWED=NO`
- `CODE_SIGNING_REQUIRED=NO`
- `CODE_SIGN_IDENTITY=""`

It packages the resulting `.app` under `Payload/Astra.app` and zips that directory as `Astra-unsigned.ipa`. The workflow does not require an Apple Developer account, certificate, provisioning profile, or Team ID.

**An unsigned IPA is not directly installable.** It must be signed later using an appropriate Apple distribution or sideloading identity. The build workflow only guarantees packaging if the CI build succeeds; device installation and signing remain separate validation steps.

## Combined release

1. Open GitHub Actions.
2. Select **Mobile Release (Unsigned iOS IPA + Signed Android APK)**.
3. Choose **Run workflow** on the intended branch.
4. Enter a unique release tag such as `v0.1.0`.
5. Choose whether the GitHub Release is a prerelease.
6. Start the workflow.

Android and iOS builds run in parallel. The packaging job runs only after both succeed. It publishes the individual APK and IPA, a combined ZIP, and SHA-256 checksums in one GitHub Release.

## Verification still required

- [ ] Latest clean CI run passes on both GitHub-hosted runners and uploads both APK and IPA artifacts.
- [ ] Verify APK signature identity against the expected keystore certificate.
- [ ] Verify the IPA archive contains `Payload/Astra.app/Info.plist` and is unsigned.
- [ ] Sign the IPA through the intended downstream sideload/distribution process and install it on a physical iPhone/iPad.
- [ ] Install the Android APK on physical hardware.
- [ ] Validate launch, orientation, safe areas, composition creation, layer creation, persistence, media import, preview, and export as those systems are implemented.
- [ ] Verify combined ZIP contents and SHA-256 checksums.
