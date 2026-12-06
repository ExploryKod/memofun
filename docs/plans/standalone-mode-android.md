# Plan: standalone mode (no API) and an Android app with Capacitor

Status: **in progress** (step 1 coded on `feature/data-mode-switch` in memofun-front). Personal use only.

## Goal

Run the front **without the API**, from a local **content bundle**, on a phone as an Android app (APK, no Google
Play, no web hosting). Progress is kept on the phone.

## Scope: quizzes and memory cards only, no courses

The phone is for **keeping what is learned fresh while away from the computer**: quizzes and memory cards. The
**courses are studied on the computer** and are **not exported**. The bundle therefore holds only:

- the catalog (programs, groups, quiz titles and order),
- the quizzes (questions, answers, `help`),
- the memory cards.

Consequences: no course texts and **no course images (the IBM slides) on the phone**, a much smaller bundle, and
less copyrighted material on the device. In bundle mode, every link to a course (course tree, "course" buttons,
`/course/:quizId`) is hidden through a `courses` feature flag (off in bundle mode), like the other server-only
features. Quizzes and cards stay derived from the transcripts, so the copyright notice still applies: the bundle
stays outside git and the APK is never shared.

## Decisions

- **The bundle is built locally and never pushed to GitHub.** It holds the course material (copyrighted, personal
  use only, see the README notice), so it lives **outside every repository** (`../../memofun-bundle` from `memofun-api`, i.e. next to the parent repository; configurable)
  and is only copied into the app build.
- **Each content update = rebuild the APK** with Capacitor (the bundle is shipped inside the app).
- **Later**: an "upload pack" feature to add quizzes and cards from the phone itself. The bundle is therefore made
  of **packs, one per program**, from the start, so that importing a pack later reuses the same format.
- **Not now**: creating quizzes in local mode; Dexie / IndexedDB (answers are small, `localStorage` is enough for
  the first version); progress export/import between API mode and local mode (planned later, see below).
- Local mode has **no accounts, no hosting or joining a quiz, no chat, no courses**: those routes and links are
  hidden.

## What the front depends on today

- Data services already expose small `Observable` methods: `CatalogService.groups()`, `CourseService.list()/get()/assetUrl()`,
  `MemoryCardService.cards()`, `QuizService` (public quizzes, quiz by id, questions), `PracticeErrorsService`.
- `PracticeErrorsService` already has a local ("browser", `localStorage`) storage.
- Server-only: `SocketIoModule` and the auth interceptor in `app.config.ts`; routes `login`, `register`,
  `my-quizzes`, `host`, `join`; `environment.useFakeApi` checks spread in the services.

## Steps

1. **Two runtime switches in Settings** (coded, `feature/data-mode-switch`): *API* and *local bundle*, both on by
   default, saved on the device (`localStorage`), page reloaded on change. The source in use is computed at start
   (`config/data-source.ts`): API on and reachable → **api**; else bundle on and found → **bundle** (automatic
   fallback, shown in the header); else **sample** data (the existing `assets/data/quizzes.json`, labelled as a
   demo). No build flag: `useFakeApi`, `dataMode` and a separate build configuration were removed. The bundle is
   detected by `assets/bundle/manifest.json` (it must contain a `schemaVersion`, so an `index.html` served by a
   single-page host is not taken for a bundle). API switch off = no request to the server. Features that need the
   server (accounts, courses, user quizzes, live quizzes) are off unless the source is the API (`canMatch` guards,
   `requireFeature`). Hash URLs only inside Capacitor (`window.Capacitor`). Progress stays **separate** per source
   (account on the API, this device otherwise).
2. **Bundle format and generator** (`content:bundle` in `memofun-api`; also writes `manifest.json` with
   `schemaVersion`, `builtAt`, `quizCount`, `cardCount`): reuses `loadContent`, `loadCourses`,
   `loadCatalog`, so the validation is the same as `content:check`. Output in `../../memofun-bundle/` (outside the parent repository; the command refuses a folder inside a git repository): one JSON
   **pack per program** (`schemaVersion`, catalog, quizzes, memory cards). **No courses, no images.**
3. **Bundle implementations of the services**, same public methods: catalog, memory cards, public quizzes
   (`CourseService` is not needed); `PracticeErrorsService` already uses the browser storage without an account.
   **Not done yet: until then the `bundle` source still calls the API methods of the services.**
4. **Run it in the desktop browser without the API** (API switch off, bundle files copied into `assets/bundle/`): if
   it works there, it works in Capacitor.
5. **Keep the bundle out of git** (see the safeguards below).
6. **Capacitor**: `webDir` = the build output (`dist/quizzy-front`, probably `…/browser`: check after the first
   build), `cap add android`, `cap sync`, Material Icons font bundled locally (offline), back button and safe areas.
7. **One script `scripts/build-apk.sh`**: `content:bundle` → front `nx build` (production) → copy the bundle into `assets/bundle/` of the build → `cap sync android` → Gradle
   `assembleDebug` → `adb install -r` (or copy the APK).

## Safeguards (the courses must never reach GitHub)

- The bundle folder is outside the repositories.
- Front `.gitignore`: `dist/`, `android/app/src/main/assets/public/` (where `cap sync` copies the web build, bundle
  included), `*.apk`, `*.aab`, `*.jks`, `*.keystore`, `local.properties`.
- `scripts/check-private-repos.sh` (run at every start and by `push-on-main.sh`) also fails if any repository
  **tracks** a bundle file, `android/**/assets/public`, an APK or a keystore.
- The APK contains quizzes and cards derived from the courses: **never publish or share it**.

## Updating the app

`adb install -r` keeps the app data (progress) **only if the signing key is the same**. Keep the same debug
keystore on this computer; if the key changes, Android refuses the update and the app must be uninstalled, which
**erases the progress**. Until the progress export exists, do not change the key.

## Later

- **Upload pack**: import a pack file from the phone (file picker) into IndexedDB. Packs are text only (no
  images), so they stay small.
- **Progress export/import** between API mode and local mode: one `memofun-backup.json` (`schemaVersion`, answers
  with `updatedAt`, settings), keyed by the stable quiz and question ids; the API gets export/import endpoints.
- IndexedDB (Dexie), quiz creation in local mode, spaced repetition.

## You run (installs and Android tools)

`@capacitor/core`, `@capacitor/cli`, `@capacitor/android`, the Material Icons font package; JDK and the Android
SDK (normally through Android Studio) for the APK.
