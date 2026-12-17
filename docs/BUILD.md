# Build and Release

## Local build

Requirements: macOS, Xcode with iOS 16 SDK support, and XcodeGen.

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project Luma.xcodeproj -scheme Luma -destination 'generic/platform=iOS Simulator' build
```

## GitHub Actions

`.github/workflows/ios.yml` runs on macOS and builds the iOS Simulator target on every push and pull request. The simulator build does not require signing credentials.

A signed IPA is produced when the repository variable `IOS_SIGNING_ENABLED` is set to `true` and these repository secrets are configured:

- `IOS_CERTIFICATE_BASE64`: base64-encoded Apple Distribution .p12 certificate.
- `IOS_CERTIFICATE_PASSWORD`: password for the .p12.
- `IOS_PROVISIONING_PROFILE_BASE64`: base64-encoded App Store or Ad Hoc provisioning profile.
- `IOS_TEAM_ID`: Apple Developer Team ID.

The workflow imports the certificate into a temporary keychain, installs the provisioning profile, archives the app and exports an IPA. The bundle identifier is `com.toxxictech.lumaeditor`; the provisioning profile must match it.

To encode signing files:

```sh
base64 -i distribution.p12 | pbcopy
base64 -i profile.mobileprovision | pbcopy
```

Do not commit certificates, profiles, passwords or private keys. For App Store upload, configure App Store Connect distribution and upload separately; this workflow only creates the signed IPA artifact.

## Artifacts

- Unsigned simulator build: `Luma-iOS-Simulator` (zip).
- Signed device build when signing is enabled: `Luma-iOS-IPA` (ipa).
