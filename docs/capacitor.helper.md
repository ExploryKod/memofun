# Capacitor helper: from the content to the APK on the phone

How memofun runs **without the API** as an **Android app** (debug APK, no Google Play). This is the whole
process, from the beginning to the APK, with the traps met on the way. Personal use only.

Design and decisions: [plans/standalone-mode-android.md](plans/standalone-mode-android.md).

## What you get

- The front (Angular) packaged in an Android app with Capacitor.
- **Quizzes and memory cards only**: no courses, no course images. Courses are studied on the computer.
- Progress (answers, errors to practice) kept on the phone, separate from the API's.
- Two switches in Settings: **API** on/off and **bundle** on/off. Both off = the built-in sample data.

## The rule that matters

The bundle holds quizzes and cards **derived from copyrighted courses** (IBM, Google). So:

- the bundle lives **outside every git repository** and is never pushed;
- the **APK contains it: never share it, never publish it**;
- the course slides (`src/assets/courses/`) are **excluded from the build** (`project.json`, assets `ignore`),
  so they are in neither the web build nor the APK.

## Once: install the tools (computer)

| What | Check | Notes |
|---|---|---|
| Node 24+ | `node -v` | Capacitor 9 needs it |
| JDK | `java -version` | 21 worked |
| Android SDK | `ls ~/Android/Sdk` | `ANDROID_HOME` points to it; needs `platforms`, `build-tools`, `platform-tools`, `cmdline-tools` |
| Android platform **37.0** | `ls ~/Android/Sdk/platforms` | see the trap below |

Android Studio is not required to build: the SDK command-line tools and Gradle are enough.

**Trap: the platform package name.** The Capacitor 9 project asks for `compileSdkVersion = 37` (see
`android/variables.gradle`). The package is named with a minor number:

```sh
# `platforms;android-37` does NOT exist ("Failed to find package")
~/Android/Sdk/cmdline-tools/latest/bin/sdkmanager "platforms;android-37.0"
```

`sdkmanager` is not on the PATH: use the full path. To list what exists:
`~/Android/Sdk/cmdline-tools/latest/bin/sdkmanager --list`. Official pages: Android developer site, "SDK
platform release notes" and "sdkmanager".

## Once: add Capacitor to the front (already done, here for the record)

From `memofun-front/` (we use pnpm; the front is Angular, Capacitor is framework-agnostic):

```sh
pnpm add @capacitor/core @capacitor/android
pnpm add -D @capacitor/cli          # the `cap` command, computer only
pnpm exec cap init                  # name: memofun, id: com.explorykod.memofun
```

- **The app id is the app's identity on Android.** Changing it later makes a new app: the progress is not kept.
- In `capacitor.config.ts` set `webDir: 'dist/quizzy-front/browser'` (Angular builds into a sub-folder; the
  default `'dist'` copies the wrong folder).
- Do **not** set `androidScheme`: keep the default (the app's storage origin depends on it).

Then build the web app once (`cap add` needs `webDir` to exist) and add the platform:

```sh
pnpm nx build
pnpm exec cap add android          # creates android/
```

`android/` is committed, except what its own `.gitignore` and the front `.gitignore` hide: the web copy
(`android/app/src/main/assets/public`), `build/`, `.gradle/`, `local.properties`, `*.apk`, `*.aab`, `*.jks`,
`*.keystore`.

## Each time the content changes: build the bundle

From `memofun-api/` (validates like `content:check`; refuses a folder inside a git repository):

```sh
pnpm content:bundle                 # writes ../../memofun-bundle (next to the parent repository)
```

Then copy it to the front, where the build picks it up (this folder is gitignored):

```sh
cp -r ../../memofun-bundle/. ../memofun-front/src/assets/bundle/
```

(The planned `scripts/build-apk.sh` will do these steps; it does not exist yet.)

## Each time: build the APK

From `memofun-front/`:

```sh
rm -rf android/app/src/main/assets/public      # so no old file stays
pnpm nx build                                   # production web build
pnpm exec cap sync android                      # copies the build into android/
cd android && ./gradlew assembleDebug           # first run downloads Gradle (needs internet), ~2 min
```

Result: `android/app/build/outputs/apk/debug/app-debug.apk` (about 6 MB).

Check what is inside before installing:

```sh
unzip -l android/app/build/outputs/apk/debug/app-debug.apk | grep -c "assets/courses"   # must be 0
unzip -l android/app/build/outputs/apk/debug/app-debug.apk | grep "assets/bundle"       # manifest + packs
```

## Install on the phone

Enable USB debugging on the phone, plug it in:

```sh
~/Android/Sdk/platform-tools/adb devices        # must say "device" (accept the prompt if "unauthorized")
~/Android/Sdk/platform-tools/adb install -r android/app/build/outputs/apk/debug/app-debug.apk
```

`-r` replaces the app and **keeps its data (progress)**, but only if the APK is signed with the **same key**.
The debug key is created by Gradle on this computer (`~/.android/debug.keystore`): **back it up outside git**. With
another key Android refuses the update, and the app must be uninstalled first, which erases the progress.

## What to check on the phone

- The app opens, the header pill shows the bundle, quizzes and cards work with no network.
- Material Icons: the font is loaded from Google's servers (`src/index.html`), so offline the icons may show as
  text. To do: ship the font inside the app.
- Answers and errors survive closing and reopening the app (Settings: "Practice on errors" must be on).
- Hardware back button (to do: a listener, run inside `ngZone.run`).

## Traps met (and why)

| Symptom | Cause | Fix |
|---|---|---|
| `Failed to find package 'platforms;android-37'` | minor number in the name | `platforms;android-37.0` |
| `sdkmanager: command not found` | not on the PATH | full path under `~/Android/Sdk/cmdline-tools/latest/bin/` |
| Course slides in the app | the build copies all of `src/assets` | exclude `courses/**` in `project.json` |
| Production build fails with the Google Fonts 403 | only in the Claude sandbox (no network) | harmless on your machine; a `--configuration=development` build writes the output |
| Production build over a stylesheet budget | `@extend` copied the typography CSS into each component | text presets and the button are mixins (`scss/abstracts/_presets.scss`) |

## Still to do

- `scripts/build-apk.sh` (bundle → build → copy → sync → Gradle → `adb install -r`).
- `scripts/check-private-repos.sh`: fail if a repository tracks a bundle file, `android/**/assets/public`, an
  APK or a keystore.
- Material Icons font inside the app; back button; your own app icon and splash screen (the generated ones are
  Capacitor's defaults).
- Later: upload a pack from the phone; progress export/import between API and bundle.
