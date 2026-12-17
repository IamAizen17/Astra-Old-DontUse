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

The app bundle identifier is `com.toxxictech.lumaeditor`. The app icon is compiled from `Sources/LumaEditor/Assets.xcassets/AppIcon.appiconset` via `ASSETCATALOG_COMPILER_APPICON_NAME=AppIcon`. Never commit certificates, private keys or provisioning profiles.


## Branch verification

The iOS CI workflow runs on every branch push. The unsigned IPA workflow is intentionally restricted to `main` pushes and manual dispatch; a passing simulator test run does not prove that an archive or IPA build succeeds.
