# Build and CI

Luma is built and tested remotely on GitHub-hosted macOS runners. A local Mac is not required.

## Continuous integration

`.github/workflows/ios.yml` runs on pushes, pull requests and manual dispatch. It:

1. Selects Xcode and installs XcodeGen.
2. Initializes CoreSimulator and installs the Xcode 16.4-compatible iOS 18.5 runtime only when it is missing.
3. Creates and boots an iPhone 16-class simulator compatible with the selected runtime.
4. Runs XCTest on that simulator.
5. Uploads the XCTest result bundle for diagnostics.

This workflow is test-only. It does not create a simulator app artifact, perform a separate Release device build, or package an IPA.

## IPA build

`.github/workflows/build-ipa.yml` runs automatically on pushes to `main` and can be started manually from GitHub Actions. Manual runs offer 7, 14, 30 or 90-day artifact retention. Automatic builds default to 7 days.

The artifact is named `Luma-iOS-unsigned-IPA` and contains `Luma-unsigned.ipa`. It is unsigned, so it is not directly installable or App Store-ready. Sign it with a valid Apple distribution/development certificate and provisioning profile using a compatible signing tool before installation or distribution.

## Local build (optional)

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project Luma.xcodeproj -scheme Luma -destination 'generic/platform=iOS Simulator' build
```

The app bundle identifier is `com.toxxictech.lumaeditor`. Never commit certificates, private keys or provisioning profiles.
