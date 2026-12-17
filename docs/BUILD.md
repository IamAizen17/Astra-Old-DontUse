# Build and CI

Luma is built and tested remotely on GitHub-hosted macOS runners. A local Mac is not required.

## GitHub Actions

The workflow `.github/workflows/ios.yml` runs for pushes to every branch, pull requests and manual dispatch. It generates the Xcode project, runs XCTest on an iOS Simulator, builds the simulator app, builds a Release device app with signing disabled, and packages it as `Luma-unsigned.ipa`.

Download the IPA from the successful Actions run under Artifacts. The IPA is intentionally unsigned. Sign it with KSign or another compatible signing utility using a valid certificate and provisioning profile before installation. An unsigned IPA cannot be installed directly by iOS.

## Local build (optional)

```sh
brew install xcodegen
xcodegen generate
xcodebuild test -project Luma.xcodeproj -scheme Luma -destination 'platform=iOS Simulator,name=iPhone 16'
```

The app bundle identifier is `com.toxxictech.lumaeditor`. Signing eligibility depends on the certificate, profile, device registration and Apple's current rules. Never commit certificates, private keys or provisioning profiles.
