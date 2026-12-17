# Build and CI

Luma is built and tested remotely on GitHub-hosted macOS runners. A local Mac is not required.

## Continuous integration

`.github/workflows/ios.yml` runs on pushes, pull requests and manual dispatch. It:

1. Selects Xcode and installs XcodeGen.
2. Initializes CoreSimulator's device cache and installs the Xcode 16.4-compatible iOS 18.5 runtime only when it is missing.
3. Selects and boots an available iPhone Simulator dynamically.
4. Runs XCTest on that simulator.
5. Builds the simulator app.
6. Builds the Release iOS device app without signing.
7. Packages and uploads an unsigned IPA.

The workflow does not assume a particular simulator model or runtime name.

## IPA build

`.github/workflows/build-ipa.yml` runs automatically on pushes to `main` and can be started manually from GitHub Actions. Manual runs offer 7, 14, 30 or 90-day artifact retention. Automatic builds default to 7 days.

The artifact is named `Luma-iOS-unsigned-IPA` and contains `Luma-unsigned.ipa`. It is unsigned, so it is not directly installable or App Store-ready. Sign it with a valid Apple distribution/development certificate and provisioning profile using a compatible signing tool before installation or distribution. The default artifact retention is 7 days.

## Local build (optional)

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project Luma.xcodeproj -scheme Luma -destination 'generic/platform=iOS Simulator' build
```

The app bundle identifier is `com.toxxictech.lumaeditor`. Never commit certificates, private keys or provisioning profiles.
