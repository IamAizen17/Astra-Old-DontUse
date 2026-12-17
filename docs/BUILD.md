# Android APK and iOS IPA Builds

GitHub Actions orchestrates Expo Application Services (EAS) cloud builds. The two platform jobs run independently, wait for their native builds to finish, download the binaries and publish them as GitHub Actions artifacts.

## Outputs

- Android: `Luma-Video-Editor-Android.apk`
- iOS: `Luma-Video-Editor-iOS.ipa`

The Android production profile requests an APK, not an Android App Bundle. The iOS production profile uses internal distribution and creates a provisioned IPA for eligible registered devices. App Store distribution is a separate release configuration.

## One-time setup

1. Create an Expo account at https://expo.dev.
2. Create an Expo project for `luma-video-editor` and copy its project UUID.
3. Create an Expo access token.
4. In GitHub, open Settings -> Secrets and variables -> Actions and add:
   - `EXPO_TOKEN`: the Expo access token.
   - `EAS_PROJECT_ID`: the Expo project UUID.
5. Configure EAS signing credentials for Android and iOS. Use an authenticated local EAS CLI session and the same project ID. EAS can manage the Android keystore and Apple signing credentials. iOS internal distribution requires Apple Developer Program access and valid device provisioning.

The dynamic app config reads `EAS_PROJECT_ID` from the environment. Do not commit access tokens, signing certificates or provisioning profiles.

## Run a build

Push to `main`, or open Actions -> Luma Mobile Builds -> Run workflow. Both platform jobs run independently.

When the workflow completes, open the workflow run's Artifacts section and download the Android APK and iOS IPA. Artifacts are retained for 14 days.

The workflow checks the required secrets before starting a cloud build and runs the TypeScript check first.

## Local commands

```sh
npm install
npm run typecheck
EAS_PROJECT_ID=<your-project-uuid> npx eas-cli build --platform android --profile production
EAS_PROJECT_ID=<your-project-uuid> npx eas-cli build --platform ios --profile production
```

## Signing and distribution

- EAS Build handles Android and iOS native compilation and signing.
- iOS internal distribution is not App Store submission. App Store releases require an App Store distribution profile and App Store Connect configuration.
- Android Play Store submission is not part of this workflow. The workflow produces an installable APK for testing and direct distribution.
