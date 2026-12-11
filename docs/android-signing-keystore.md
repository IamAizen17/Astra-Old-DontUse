# Android signing keystore

The Android release workflow requires a persistent signing identity. Generate it once using the manually triggered **Generate Android Signing Keystore** workflow.

## Before running the generator

1. Open **Settings → Secrets and variables → Actions** for this repository.
2. Create the repository secret `ANDROID_KEYSTORE_PASSWORD` with a strong password you control.
3. Do not put the password in a workflow file, documentation, issue, commit, or workflow input.

The generator uses that secret as both the PKCS12 store password and private-key password. The alias is `astra-release`.

## Generate it once

1. Open **Actions → Generate Android Signing Keystore**.
2. Select **Run workflow**.
3. Enable the confirmation checkbox and start the workflow.
4. Download the `astra-android-signing-material` artifact from the successful run before its one-day retention expires.

The artifact contains:
- `astra-release.p12`: the keystore. Keep a secure offline backup.
- `astra-release.p12.base64`: the value needed by the Android release workflow.
- `README.txt`: the setup summary.

Copy the complete contents of `astra-release.p12.base64` into the `ANDROID_KEYSTORE_BASE64` repository secret.

## Required release secrets

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_PASSWORD` | Password you created before generation |
| `ANDROID_KEYSTORE_BASE64` | Full contents of the generated Base64 file |
| `ANDROID_KEY_ALIAS` | `astra-release` |
| `ANDROID_KEY_PASSWORD` | Same password as `ANDROID_KEYSTORE_PASSWORD` |

## Critical security and recovery notes

- The Base64 file is not encryption. Anyone who obtains it and the password can use the signing key.
- GitHub Actions artifacts are accessible to people with sufficient repository permissions. Download the artifact promptly and store it in a secure password manager or encrypted backup location.
- Never commit the keystore, Base64 output, or password to Git, even if the repository is private. Private repository access can expand, and Git history is persistent.
- Do not run the generator again after setting `ANDROID_KEYSTORE_BASE64`. The workflow refuses to replace an existing identity.
- Losing the keystore can prevent you from signing future APK updates with the same identity. Keep secure backups.
- This keystore is only for Android. Astra's unsigned iOS IPA does not use it.
