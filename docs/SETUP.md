# TeachHope setup: the release key

Android only installs an update if it is signed with the same key as the version
already on the phone. TeachHope's release builds are signed in GitHub Actions with
your own key, which you make once and keep safe. You do these steps yourself; the
key and its passwords never go into the repository or into a chat.

> **Keep a safe copy of the keystore file and its passwords.**
> If you lose the keystore, or forget its passwords, you can never update the
> installed TeachHope again. You would have to uninstall it, which deletes its
> data on the phone (timetable, ticks, saved ideas), and install a new build
> signed with a new key.

## 1. Make the keystore (once)

You need `keytool`, which comes with Java. Android Studio includes it, or install a
JDK such as Temurin 17 or newer.

**Windows (PowerShell):**

```powershell
cd $HOME\Documents
keytool -genkeypair -v -keystore teachhope-release.jks -storetype JKS `
  -keyalg RSA -keysize 2048 -validity 10000 -alias teachhope
```

If Windows says `keytool` is not found, use the full path, for example
`& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"` in place of `keytool`.

**Mac or Linux:**

```bash
cd ~/Documents
keytool -genkeypair -v -keystore teachhope-release.jks -storetype JKS \
  -keyalg RSA -keysize 2048 -validity 10000 -alias teachhope
```

It asks for:

1. **A keystore password.** Choose a long one and write it down. This is `KEYSTORE_PASSWORD`.
2. Your name and the other questions. Any answers are fine; they are stored in the key.
3. **A key password.** Press Enter to use the same password as the keystore, or
   choose another and write it down. This is `KEY_PASSWORD`.

The alias is `teachhope`. This is `KEY_ALIAS`.

You now have `teachhope-release.jks`. Never put it inside the TeachHope project
folder, so it can't be committed by mistake.

## 2. Turn the keystore into text for GitHub

GitHub secrets hold text, so the keystore file is stored as base64 text.

**Windows (PowerShell):**

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$HOME\Documents\teachhope-release.jks")) | Set-Content -NoNewline "$HOME\Documents\keystore-base64.txt"
```

**Mac:**

```bash
base64 -i ~/Documents/teachhope-release.jks -o ~/Documents/keystore-base64.txt
```

**Linux:**

```bash
base64 -w 0 ~/Documents/teachhope-release.jks > ~/Documents/keystore-base64.txt
```

Open `keystore-base64.txt` and copy all of it. It is one long line.

## 3. Add the four GitHub secrets

1. Open the repository on GitHub.
2. Go to **Settings > Secrets and variables > Actions**.
3. Press **New repository secret** four times, once for each row:

| Name | Value |
|---|---|
| `KEYSTORE_BASE64` | All the text from `keystore-base64.txt` |
| `KEYSTORE_PASSWORD` | The keystore password from step 1 |
| `KEY_ALIAS` | `teachhope` |
| `KEY_PASSWORD` | The key password from step 1 (the same as the keystore password if you pressed Enter) |

Names must match exactly, in capitals. GitHub never shows a secret again after you
save it, and it is not passed to pull requests from other people's copies of the
repository.

Then delete `keystore-base64.txt`. You don't need it again; you can always make it
again from the keystore.

## 4. Keep a safe copy

Keep the keystore and both passwords in at least two places that only you can
open, for example:

- `teachhope-release.jks` in a private cloud folder **and** on a USB stick.
- The passwords in a password manager.

Don't email the keystore or its passwords, and don't put them in the repository,
a chat or a shared folder.

## 5. Build a release

1. On GitHub, open **Actions > Check and release**.
2. Press **Run workflow** on `main`.
3. When it finishes, open the run and download **TeachHope-release-apks**.
   It holds `TeachHope-<version>-arm64.apk` (for almost every modern phone), the
   other phone types, and `SHA256SUMS.txt`.

Pushing a tag such as `v1.0.0` builds a release too.

If a secret is missing, the release job stops at **Check signing secrets** and
lists which ones. No APK is built then, and nothing is ever signed with the debug key.

## 6. Check that a build uses your key (optional)

The workflow already refuses an APK signed with the debug key, and prints the
SHA-256 of the signing certificate. To compare it with your keystore:

```bash
keytool -list -v -keystore teachhope-release.jks -alias teachhope
```

The `SHA256:` line should match the one in the workflow log (ignoring colons and case).

## 7. Copy releases to Google Drive (optional)

The release workflow can copy the arm64 APK to a Drive folder named `TeachHope`. It uses rclone with the **drive.file** access, which lets it see and change only the files it made itself, never the rest of your Drive. Do not use a service account: it has no storage in a personal Drive.

1. On a computer with a web browser, install rclone from https://rclone.org/downloads/.
2. Run `rclone config` and answer:
   - `n` for a new remote, and name it `gdrive` (the workflow uses this name).
   - Storage: `drive` (Google Drive).
   - client_id and client_secret: leave empty.
   - scope: choose **drive.file** ("Access to files created by rclone only").
   - service_account_file: leave empty.
   - Edit advanced config: `n`. Use auto config: `y`. A browser opens: sign in and allow.
   - Shared drive: `n`. Then `y` to keep the remote, and `q` to quit.
3. Show the file with `rclone config file`, open it, and copy everything under `[gdrive]`, including that line.
4. In GitHub, open the repository's **Settings > Secrets and variables > Actions**, choose **New repository secret**, name it `RCLONE_CONF`, and paste the text.

If `RCLONE_CONF` is missing, the release still finishes; only the Drive copy is skipped. Treat the secret like a password: anyone with it can read and change the files rclone made in your Drive.
