# One Hundo agent instructions

Shared project guidance for every agent.
CLAUDE.md imports this file for Claude.
Use your session's equivalents for
Claude-specific tools and hooks.

For pull request work, follow
[REVIEWING.md](REVIEWING.md):
@REVIEWING.md
When authoring a pull request, follow
[WORKFLOW.md](WORKFLOW.md):
@WORKFLOW.md
For local time and notifications, follow
[PREFERENCES.md](PREFERENCES.md):
@PREFERENCES.md
For decisions and session handoffs, follow
[CONTINUITY.md](CONTINUITY.md):
@CONTINUITY.md

Use your agent's default branch prefix
and target main. Push to your own branch.
CI can commit snapshots to PR branches,
so fetch the head before pushing.

If the session hook is unavailable, get
the shared scripts and the pinned
checkers with:

```sh
bash .github/setup-ci.sh
export PATH="$HOME/.cache/app-venv/bin:$PATH"
```

One Hundo: a SwiftUI iOS fitness-challenge
tracker (e.g. 100 push-ups a day). The owner
develops entirely from an iPhone via Claude
Code; there is no Mac. What the app does:
`docs/PRODUCT.md`; keep it updated as
features land. A feature built over
several PRs gets its own plan doc; once it
has shipped and been checked, move what
still matters to the docs here and delete
the plan (git keeps it).
iCloud sync (1.1): `docs/ICLOUD.md`.
Before a release: `docs/RELEASE.md`.

## Building
- This container is Linux: nothing
  Swift/Xcode builds locally. CI is the
  compiler.
- CI is shared. `ios-build.yml` and
  `record-snapshots.yml` call the template's
  `app-ci.yml`, `testflight.yml` its
  `app-upload.yml`, `pages.yml` its
  `app-pages.yml` and `snapshot-status.yml`
  its `app-status.yml`, all pinned to one
  release of `Gastly92/ios-template`, and run
  its scripts at that release from `.ci`. The
  pin is whatever `ios-build.yml` says
  (`app-ci.yml@v...`): read it there, as a
  version written in a doc goes stale. A CI
  or script fix is made in the template and
  reaches here as a Dependabot PR moving
  every pin to the new release: check its CI
  and the release notes; the maintainer
  merges.
- How that CI works is the template's to
  explain, at the release pinned, not this
  file's: the jobs and test sessions, what a
  docs-only PR or push skips, when a run
  reuses an earlier one, which stalls get a
  second try, how images are recorded and
  what holds a merge. Read its `AGENTS.md`
  ("Building") and `docs/` at that release,
  `docs/CI-REUSE.md` above all. After running
  `.github/setup-ci.sh`:

  ```sh
  git -C .ci show HEAD:AGENTS.md
  git -C .ci show HEAD:docs/CI-REUSE.md
  ```

  or open the tag on GitHub. A green check
  alone doesn't say a build was tested: read
  the run's summary, and report reuse as
  WORKFLOW.md says.
- This app's settings: `ui-tests`
  (`DetailScreenTests`, `CustomFormTests`,
  `SettingsTests`) and `compiled-strings`,
  the same in `ios-build.yml` and
  `record-snapshots.yml`, and TestFlight's
  `entitlements` and `build-settings`.
  `parallel` is off, as the account's few
  Macs queue, so one Mac runs every session;
  with it on, check `main` and `ui` stay
  balanced when adding a slow UI test class.
  `schema-build.yml` calls the template's
  `app-schema.yml`, which supplies the Swift
  helper only for schema builds.
  This app's own workflows' `runs-on` follow
  the template's runner image: change them
  with the release that moves Xcode, listing
  the label in `.github/actionlint.yaml` if
  actionlint doesn't know it. `CI Gate`
  (`gate.sh`, a job of `ios-build.yml`
  itself) is the single pass/fail check for a
  PR and needs the shared jobs (`Checks`) and
  this app's `Entitlements` job; keep its
  name stable.
- Tests: `OneHundoTests/` (unit tests for
  logic in `OneHundo/Models/`) and
  `OneHundoUITests/` (XCTest UI tests that
  launch the app and check the screen). Both
  run in the scheme's test action.
- Screens: every full screen is a view in
  `OneHundo/Views/Screens/` (one per file;
  pieces of screens go in
  `Views/Components/`). Each screen and
  screen state has a case in `ScreenID`
  (`Support/`, also compiled into the UI
  tests) and is shown by `ScreenHost`, which
  UI tests open directly with `-showScreen
  <id>`. CI's `Screen list` check fails if a
  screen in `Views/Screens/` isn't in
  `ScreenHost`. Screens that need challenges
  are listed in `AppLaunch.seededScreens`
  (`AppLaunch.sample(for:)` picks a variant
  of the sample data for other states).
  `Build & Test`'s `Screen list gate`
  (`.github/scripts/unpictured.sh`) fails
  on view code no ScreenID draws (from the
  localization shard's coverage), so every
  state gets a snapshot. Lines that are
  never drawn (what a tap does, a sheet's
  contents) go in `.github/unpictured.txt`
  with why.
- Accessibility: use system colors and
  text styles (or `@ScaledMetric` for big
  custom sizes) so text scales and both
  light and dark mode work; the
  `fixed_font_size` lint rule flags fixed
  sizes. Large text snapshots show every
  screen scaled. There's no automated
  accessibility audit: Xcode's audit
  stalled at random on CI's simulators, so
  it was removed. Check VoiceOver and the
  largest text size on the phone by hand
  when screens change.
- All user-facing text must be translated
  (English and Korean; see Languages in
  `docs/PRODUCT.md`):
  - In views, pass literals to `Text`,
    `Label`, `Button`, etc. Helper parameters
    that reach `Text` are
    `LocalizedStringKey`, not `String`. Never
    join text with `+` (one literal, or a
    `"""` literal with `\` line breaks).
  - Text built in `Models/` or `Support/`
    uses `String(localized:)`, as whole
    sentences (no gluing words together). A
    SwiftLint rule flags plain sentences
    there.
  - Every string goes in
    `OneHundo/Localizable.xcstrings` with
    its Korean (`ko`) translation, in the
    same PR; edit its JSON by hand (no
    Xcode here). The key is the string as
    the compiler writes it: an
    interpolated `Int` is `%lld`, anything
    else `%@`. A translation may reorder
    them (`%2$@ … %1$lld`). Best effort is
    fine; native speakers check later.
  - Words that change with a number ("1 day"
    / "2 days") get plural forms in English
    (`one`, `other`); Korean has only
    `other`.
  - CI's `String catalog` check
    (`.github/scripts/check-strings.py`)
    fails on catalog keys no Swift string
    uses any more (delete them with the
    code), and on a key missing any
    language the catalog has or with
    placeholders that don't match. After
    the build, `compiled-strings.py` fails
    on strings the compiler found that
    aren't in the catalog (they'd show in
    English), and if the app lacks a
    language's folder. A new language
    needs only its translations: these
    checks and the release screens pick
    it up from the catalog.
  - `LocalizationTests` runs every `ScreenID`
    in a pseudo-language that brackets
    translatable text, and fails on
    unbracketed text.
  - The template's CI draws every screen
    in each translation for Claude to
    look over (the run's `screens`
    artifact): in a PR that changes the
    catalog and in an `iOS` run started
    by hand; see `docs/RELEASE.md`.
    Nothing in this repo is needed for
    it.
- SwiftLint runs in CI with `--strict`
  (warnings fail). Config: `.swiftlint.yml`.
  Every opt-in rule is on; the few turned
  off each say why there. When two rules
  disagree, keep the one that makes code
  shorter. No `swiftlint:disable` comments
  in code: fix the cause (a flagged line
  usually has a cleaner form), or turn the
  rule off in `.swiftlint.yml` with a
  reason. Run `.github/scripts/swiftlint.sh`
  before pushing Swift changes: CI's
  `SwiftLint` check runs the same script. It
  lints in Docker with the version the
  template pins (the session start hook
  prepares it).
- Lines max 45 chars, so a diff line fits a
  phone in portrait without wrapping. This
  covers docs, YAML and scripts too: CI's
  `Line length` check runs
  `.github/scripts/check-lines.py` (it skips
  URLs, single unbreakable words, Markdown
  tables and code blocks, and files Xcode
  owns). Indent with 2 spaces. To fit:
  - Prefer short, clear names; a long line
    often means a name could be shorter.
  - Pull deeply nested view code into a small
    helper view or property, but only where
    nesting is what pushes lines over (not
    just because).
  - Use the shared helpers: `LeadingStack`,
    `.testID(_:)`, `.fullWidth(_:)`,
    `.wrapsText()`
    (`Views/Components/ViewHelpers.swift`);
    in UI tests `App.start`,
    `app.text/button/field/bar(_:)`,
    `app.menuItem(_:on:ifTapped:)`
    (long-press; see below),
    `element.appears()`.
  - Long text uses a `"""` literal with `\`
    line breaks (one key, still one
    sentence).
  - Otherwise wrap: one argument per line is
    fine.
- Compiler warnings are errors, and every
  target builds in Swift 6 language mode, so
  data races are compile errors.
- Coverage gate
  (`.github/scripts/coverage.sh`): every line
  of the app must run in tests (unit,
  snapshot and UI tests all count); the log
  names each untested function. Keep
  decisions out of views: put them in
  `Models/` or `Support/` and unit test them.
  Pass in outside pieces (store, clock,
  notifications) so tests can fake them.
  Every button and branch in a view needs a
  UI test or snapshot that reaches it; code
  nothing can reach gets deleted. A view
  using Swift's automatic initializer shows
  its private property defaults as untested;
  give it an explicit `init`.
- UI tests launch the app with
  `App.start(seeded:)`; `-uiTesting` turns
  off UIKit animations, so a long-press never
  lands on a screen still sliding in (it
  turns into a tap). No retries or longer
  waits in UI tests, with one exception: CI's
  free runners (3 cores, no GPU) stall now
  and then, and a long-press held during a
  stall reaches the app as a tap. `menuItem`
  presses again only on that sign (menu
  missing and the tap's own screen open,
  given by `ifTapped`), after closing it, up
  to twice (`stallRetries`), and logs
  "Long-press read as a tap" in the CI log
  each time. Any other miss fails. The owner
  wants 100% coverage kept and accepts
  retries like this one: tied to a detected
  stall sign, never blind. When CI runs a
  test session once more is the template's
  rule, at the release pinned
  (`launch-stall.py` and its `AGENTS.md`):
  only on a detected stall sign, never blind,
  with a warning and a summary line. Any
  other failure stands, a failed screen jump
  included. `LocalizationCheck` reads each
  screen in one accessibility snapshot, not
  element by element: hundreds of separate
  queries a screen timed out when a runner
  stalled. Read many elements the same way in
  new UI tests. `testLongPressLogsToday` taps
  first on purpose, so this path runs every
  time. `app.focus(field)` does the same for
  a tap lost in a stall: it taps again only
  while the keyboard is missing, logging "Tap
  on a field lost";
  `testCreatePlankInSeconds` skips its first
  tap so that path runs too. Tap text fields
  with it before typing.
- A launch takes 10-15 s on CI: the iOS
  simulator keeps the 3-core runners busy
  the whole run (measured in
  gastly92/novarena PR #33), so UI tests
  launch as little as they can. With
  `-screenJumps`, `ScreenHost`'s
  `screenJumps` shows a hidden toggle
  opening a button for each screen, which
  resets the sample data for it
  (`AppLaunch.reset`, as a launch on it
  would) and builds it afresh. UI tests
  open a screen with `App.show(screen)`:
  the first launches, the rest jump
  within that app, launching again
  (logged) only if a jump fails (e.g. a
  sheet left open). Tests of the whole
  app start from `.tabs` (sample data) or
  `.tabsEmpty`; one test of the empty
  list keeps a real first launch, the
  app's normal path.
  `LocalizationCheck` checks every screen
  in one launch the same way and fails a
  screen whose jump fails; only the store
  error, which needs a store that failed
  at launch, gets its own. A test of the
  jump itself uses `app.jump(to:)`, which
  fails instead of launching the app
  (`JumpTests`). When a screen depends on
  something new (a setting, a file),
  reset it in `AppLaunch.reset` too.
- The jumps (`screenJumps`, for the app)
  and `ScreenJumping` and
  `LocalizationCheck` (for UI tests) are
  the template's `Screens` package,
  which `project.yml` lists from `.ci`
  (the template's `.github` at the
  release this repo pins), so a release
  bump brings its fixes; never edit it
  in `.ci`. The app keeps what's its
  own: `ScreenID` (`Sendable`, and
  `Jumpable` in `ScreenHost.swift`),
  what a jump resets and the check's
  allow-lists.
  Don't end a UI test, or a step of
  one, with `app.terminate()`:
  the next launch closes the app anyway,
  and an explicit terminate now and then
  hung, then failed the run ("Failed to
  terminate").
- Snapshot tests (`SnapshotTests`) take a
  picture of every `ScreenID` in light,
  dark, large text (on a screen three
  phones tall, so long screens show in
  full) and on the iPhone Duo's inner
  screen, on a fixed day
  (`\.now` environment value; views read
  "today" from it, not `Date()`). Images live
  in `OneHundoTests/__Snapshots__/`.
  How images are recorded and compared is the
  template's, at the release pinned (its
  `AGENTS.md`, "Building", with
  `docs/SNAPSHOT-APP.md` and
  `docs/IOS-UPDATES.md`): missing images, the
  `record-snapshots` label, the `Snapshots`
  hold, the iOS saved in
  `__Snapshots__/iOS.txt` and the precision.
  What to do here: CI commits missing images
  to the PR branch, so fetch before pushing
  again, and look at them in that commit, as
  a new image was only compared with itself.
  After an intended visual change, add the
  `record-snapshots` label first, then push,
  and don't delete images in that push; the
  label comes off after one recording, so a
  later visual change needs it again. A
  failed comparison uploads `snapshot-diffs`.
  A run GitHub holds behind "Approve and run"
  is the owner's to approve: inspect it,
  never approve it yourself. Re-record after
  Xcode, iOS or snapshot library updates.
  Nothing animated on a snapshot screen (a
  `ProgressView` spinner draws a different
  frame each run): use a still image. Don't
  loosen `precision: 0.9999`: at 0.99 a
  changed date format passed.
  Tests run in US English and UTC whatever
  the simulator's settings (`project.yml`
  scheme, `App.start`).
- `AppStoreTests` draws the App Store
  screenshots the same way (large and
  medium iPhone sizes and the iPhone
  Duo's inner screen; light, `Showcase`
  data, drawn by `AppStoreShots`, the
  template's file taken unchanged, and
  framed and captioned by the `Screens`
  package's `Poster`, in Core Graphics,
  on each `PosterPhone`); the listing's
  text is in
  `docs/APPSTORE.md`, and
  `.github/art/app-header.sh` draws
  the product page header. Update
  both when a pictured screen or a listed
  feature changes. For a submission,
  run `.github/appstore-zip.sh` into the
  scratchpad and send the owner the zip
  (one folder per Media Manager section;
  never commit it).
- CI's `actionlint` and `ShellCheck` checks
  (steps of the template's `Quick checks`
  job) run actionlint on `.github/workflows/`
  and ShellCheck on every `*.sh`. They run at
  the versions the template pins; the cloud
  session start hook
  (`.claude/hooks/session-start.sh`) installs
  them, so run both before pushing workflow
  or script changes. Runner labels actionlint
  doesn't know yet go in
  `.github/actionlint.yaml`;
  `runner-labels.sh` fails once it knows one,
  so the entry gets dropped.
- `.github/scripts` is not this repo's: it is
  an ignored link into `.ci` (the template's
  `.github` at the release pinned), which
  `.github/setup-ci.sh` makes and
  `.gitignore` lists. Git tracks nothing in
  it, so a file added or edited there never
  reaches a commit or CI; locally it may
  linger and skew later checks, or be lost
  when `.ci` is made again, so put nothing
  there. This app's own scripts live in
  tracked paths outside it (`.github/art/`
  for the icon and header drawing,
  `.github/app-entitlements.py`,
  `.github/appstore-zip.sh`), and workflows
  and docs name them there. A fix to a shared
  script is made in `Gastly92/ios-template`
  and arrives with a release.
- Test-only Swift packages are declared in
  `Packages/TestSupport/Package.swift`
  (pinned with `exact:`), which tests
  `import TestSupport` to get. Dependabot
  opens weekly PRs for them; if snapshots
  change, re-record them before merging.
- Wrapped Swift lines go in one level (2
  spaces), never aligned by hand: SwiftLint's
  `indentation_width` rule checks it.
- Periphery (CI step after tests) fails on
  unused code. Delete it rather than ignore
  it; no `periphery:ignore` comments. For a
  real false positive, restructure the code
  or ask the owner.
  Homebrew marks it deprecated (archived
  upstream, disabled 2027-08); if it stops
  installing or supporting the current Xcode,
  remove the CI step.
- Stored data is versioned
  (`Models/Schema.swift`): the 1.0 models
  are in `SchemaV1` (frozen from the 1.0
  release on), 1.1's in `SchemaV2` (adds
  `copyID` and `loggedAt`; frozen once a
  build with it reaches TestFlight), and
  the app uses
  the latest through the `Challenge` and
  `Attempt` aliases. Never edit a released
  schema. To change a stored model, follow
  the steps in that file: a new schema
  version, a migration stage, and a test
  that the previous version's data opens
  (`StoreTests`). Users' data must never be
  lost.
- `site/` holds the App Store support and
  privacy pages, published to
  https://gastly92.github.io/one-hundo/ by
  `.github/workflows/pages.yml` (the
  template's `app-pages.yml`) on merge.
  Keep `privacy.html` true to what the app
  does (update it with the manifest).
- `OneHundo/PrivacyInfo.xcprivacy` is the App
  Store privacy manifest. Update it when
  adding tracking, collecting data, or using
  APIs Apple requires a reason for (e.g.
  `UserDefaults`/`@AppStorage`: reason
  `CA92.1`).
- Claims about the app are accurate and
  scoped, wherever they appear: the App Store
  listing and its privacy answers, posters
  and captions, `site/`, the README and
  in-app copy. Say what the app itself does,
  not what happens to the user's data
  everywhere. Before writing "nothing leaves
  the phone", "offline", "no data collected"
  or the like, account for each way out: what
  the user shares or saves on purpose (the
  Share Sheet, Files, Photos), what the
  system syncs or backs up (iCloud, CloudKit,
  device backups, App Groups and the
  Keychain), and every outside service the
  app or its backend talks to (an API, a
  sign-in, a bank or AI provider). Name the
  exception or narrow the claim, and keep the
  listing, the privacy manifest and the
  privacy page saying the same thing. A claim
  no test or code path backs is rewritten or
  dropped. For this app: challenges sync
  through the user's own iCloud (CloudKit)
  when it is on, and device backups carry
  them, so say "no account, no server of
  ours", not that data never leaves the phone
  (`docs/ICLOUD.md`, `docs/APPSTORE.md`).
- Dependabot opens PRs for GitHub Actions
  (daily, for template releases) and
  test-only Swift package versions
  (weekly). Check CI and summarize
  what changed (release notes); the owner
  reviews and merges them.
- After pushing, check CI with the GitHub MCP
  tools (`actions_list`, `get_job_logs`) and
  fix failures before calling the work done.
  Re-read Swift changes carefully first,
  since each CI round trip takes a few
  minutes.
- The Xcode project is generated from
  `project.yml` by XcodeGen. Never add a
  `.xcodeproj`; put new source files under
  `OneHundo/` (picked up automatically) and
  build settings in `project.yml`. Info.plist
  is generated from `INFOPLIST_KEY_*`
  settings there. Add permission strings
  (e.g.
  `INFOPLIST_KEY_NSHealthShareUsageDescription`)
  the same way.

## Shipping to the phone (TestFlight)
- `.github/workflows/testflight.yml` (manual,
  `workflow_dispatch`) archives, cloud-signs
  with an App Store Connect API key, and
  uploads to TestFlight. Setup is done; see
  `docs/TESTFLIGHT.md` for how it was
  configured.
- After a feature PR merges, trigger it with
  `actions_run_trigger` (`run_workflow`,
  `workflow_id: testflight.yml`, `ref: main`)
  when the owner asks to ship or test on
  their phone. Verify the log shows "Upload
  succeeded". The build shows in TestFlight
  about 5–15 min later. Each upload tags its
  commit, e.g. `v0.4.6-build12`.
- Version scheme (`MARKETING_VERSION` in
  `project.yml`; Apple allows only three
  numbers):
  - 1.0.0 was the first App Store
    release. Now: patch for bug fixes,
    minor for new features. Make the bump
    in the same PR as the change.
  - Build number = workflow run number
    (automatic), shown in TestFlight as e.g.
    1.0.0 (5).
- Secrets (`APPLE_TEAM_ID`, `ASC_ISSUER_ID`,
  `ASC_KEY_ID`, `ASC_KEY_P8`) live in GitHub
  repo secrets. Never print, log, or ask for
  them.
- Bundle ID `com.gastly92.onehundo`, iOS 17+,
  iPhone only, portrait.
  `ITSAppUsesNonExemptEncryption` is NO; keep
  it that way unless adding real encryption.
- Entitlements live in
  `OneHundo/OneHundo.entitlements` (iCloud
  with CloudKit, push); Info.plist keys
  `INFOPLIST_KEY_*` can't set go in
  `OneHundo/Info.plist`. CI builds
  unsigned. The TestFlight workflow
  archives unsigned, signs the
  entitlements in ad hoc, and export
  re-signs with them. A new capability
  goes in that file and on the App ID in
  the developer portal (owner, by hand;
  `docs/TESTFLIGHT.md`). Check it with
  the workflow's `upload` input off,
  which checks the signed app. CI's
  `Entitlements` job fails if the file
  loses one iCloud sync needs
  (`.github/app-entitlements.py`); so
  does TestFlight, before it archives.
- iCloud's schema: TestFlight and App
  Store builds sync with CloudKit's
  Production environment, which only
  takes fields made in Development and
  deployed. TestFlight can't sign for
  Development, so a schema version that
  adds a field needs the one-off ad hoc
  build again and the owner's deploy
  (`docs/CLOUDKIT.md`).
- Use the template's [UDID finder](https://ios-template-tools.yasinsonui.workers.dev/udid)
  to register an iPhone. Schema builds
  check signing by default. Only enable
  private R2 delivery when requested.
  Never publish an ad hoc IPA or share
  the install file or signed links.
