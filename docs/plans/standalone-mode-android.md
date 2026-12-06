# Plan: standalone mode (no API) and an Android app with Capacitor

Status: **draft, not started** (nothing coded). Personal use only.

## Goal

Run the front **without the API**, from a local **content bundle**, on a phone as an Android app (APK, no Google
Play, no web hosting). Progress is kept on the phone.

## Decisions

- **The bundle is built locally and never pushed to GitHub.** It holds the course material (copyrighted, personal
  use only, see the README notice), so it lives **outside every repository** (`../memofun-bundle`, configurable)
  and is only copied into the app build.
- **Each content update = rebuild the APK** with Capacitor (the bundle is shipped inside the app).
- **Later**: an "upload course" feature to add a pack from the phone itself. The bundle is therefore made of
  **packs, one per program**, from the start, so that importing a pack later reuses the same format.
- **Not now**: creating quizzes in local mode; Dexie / IndexedDB (answers are small, `localStorage` is enough for
  the first version); progress export/import between API mode and local mode (planned later, see below).
- Local mode has **no accounts, no hosting or joining a quiz, no chat**: those routes and links are hidden.

## What the front depends on today

- Data services already expose small `Observable` methods: `CatalogService.groups()`, `CourseService.list()/get()/assetUrl()`,
  `MemoryCardService.cards()`, `QuizService` (public quizzes, quiz by id, questions), `PracticeErrorsService`.
- `PracticeErrorsService` already has a local ("browser", `localStorage`) storage.
- Server-only: `SocketIoModule` and the auth interceptor in `app.config.ts`; routes `login`, `register`,
  `my-quizzes`, `host`, `join`; `environment.useFakeApi` checks spread in the services.

## Steps

1. **Switch `dataMode: 'api' | 'bundle'`** in the environment and a `bundle` build configuration (like
   `development`, with `fileReplacements`). In bundle mode: no `SocketIoModule`, no auth interceptor, hash routing
   (`withHashLocation()`), server-only links hidden and their routes redirected to `/` (`canMatch`).
2. **Bundle format and generator** (`content:bundle` in `memofun-api`): reuses `loadContent`, `loadCourses`,
   `loadCatalog`, so the validation is the same as `content:check`. Output in `../memofun-bundle/`: one JSON
   **pack per program** (`schemaVersion`, catalog, courses, quizzes, memory cards) and the course images.
3. **Bundle implementations of the services**, same public methods: catalog, courses (`assetUrl` points to the
   shipped images), memory cards, public quizzes; `PracticeErrorsService` forced to the browser storage.
4. **Run it in the desktop browser without the API** (`start:bundle`): if it works there, it works in Capacitor.
5. **Keep the bundle out of git** (see the safeguards below).
6. **Capacitor**: `webDir` = the build output (`dist/quizzy-front`, probably `…/browser`: check after the first
   build), `cap add android`, `cap sync`, Material Icons font bundled locally (offline), back button and safe areas.
7. **One script `scripts/build-apk.sh`**: `content:bundle` → front `build:bundle` → `cap sync android` → Gradle
   `assembleDebug` → `adb install -r` (or copy the APK).

## Safeguards (the courses must never reach GitHub)

- The bundle folder is outside the repositories.
- Front `.gitignore`: `dist/`, `android/app/src/main/assets/public/` (where `cap sync` copies the web build, bundle
  included), `*.apk`, `*.aab`, `*.jks`, `*.keystore`, `local.properties`.
- `scripts/check-private-repos.sh` (run at every start and by `push-on-main.sh`) also fails if any repository
  **tracks** a bundle file, `android/**/assets/public`, an APK or a keystore.
- The APK contains the courses: **never publish or share it**.

## Updating the app

`adb install -r` keeps the app data (progress) **only if the signing key is the same**. Keep the same debug
keystore on this computer; if the key changes, Android refuses the update and the app must be uninstalled, which
**erases the progress**. Until the progress export exists, do not change the key.

## Later

- **Upload course**: import a pack file from the phone (file picker) into IndexedDB; images as blobs.
- **Progress export/import** between API mode and local mode: one `memofun-backup.json` (`schemaVersion`, answers
  with `updatedAt`, settings), keyed by the stable quiz and question ids; the API gets export/import endpoints.
- IndexedDB (Dexie), quiz creation in local mode, spaced repetition.

## You run (installs and Android tools)

`@capacitor/core`, `@capacitor/cli`, `@capacitor/android`, the Material Icons font package; JDK and the Android
SDK (normally through Android Studio) for the APK.
