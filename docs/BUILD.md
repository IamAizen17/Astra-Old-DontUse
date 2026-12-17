# Android APK and iOS IPA Builds

Luma uses GitHub Actions to orchestrate Expo Application Services (EAS) cloud builds. Both native binaries are downloaded into the GitHub Actions run and published as workflow artifacts.

## Outputs

- Android: `Luma-Video-Editor-Android.apk`
- iOS: `Luma-Video-Editor-iOS.ipa`

The Android production profile is configured for APK output. The iOS profile uses internal distribution, which produces an installable, provisioned IPA for registered devices. App Store distribution is a separate release profile and is not configured yet.

## One-time setup

1. Create or sign in to an Expo account at https://expo.dev.
2. Install the EAS CLI locally: `npm install --global eas-cli`.
3. Authenticate: `eas login`.
4. Create/link the EAS project from the repository root: `eas init`.
5. Copy the EAS project UUID from the Expo project settings.
6. In GitHub, open Settings -> Secrets and variables -> Actions and add:
   - `EXPO_TOKEN`: an access token created from the Expo account.
   - `EAS_PROJECT_ID`: the UUID of the linked EAS project.
7. Configure iOS signing credentials for the EAS project. EAS can manage the Apple distribution certificate and provisioning profile, but Apple Developer Program access and device registration are required for internal device distribution.

The app config reads `EAS_PROJECT_ID` from the environment in GitHub Actions. Do not commit access tokens, signing certificates or provisioning profiles.

## Run a build

Push to `main`, or open Actions -> Luma Mobile Builds -> Run workflow. The Android and iOS jobs run independently.

After both jobs finish, open the workflow run's Artifacts section and download the Android APK and iOS IPA separately. The build jobs fail early with a clear error if either required GitHub secret is missing.

## Local commands

```sh
npm install
npm run typecheck
npx eas-cli build --platform android --profile production
npx eas-cli build --platform ios --profile production
```

## Signing and distribution notes

- Android APKs are built using EAS-managed Android signing credentials.
- iOS IPA generation requires valid Apple signing credentials and provisioning. EAS prompts for credential setup when configured interactively; complete this before relying on non-interactive GitHub builds.
- Internal iOS distribution is not the same as App Store submission. App Store release requires a separate store distribution profile and App Store Connect configuration.
- GitHub Actions stores the resulting binaries for 14 days. Increase `retention-days` if longer retention is required.
