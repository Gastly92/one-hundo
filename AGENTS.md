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
several PRs gets its own plan doc (like
`docs/ICLOUD.md`). How 1.0 was built (a
finished record): `docs/HISTORY.md`.
iCloud sync (1.1): `docs/ICLOUD.md`.
Before a release: `docs/RELEASE.md`.

## Building
- This container is Linux: nothing
  Swift/Xcode builds locally. CI is the
  compiler.
- CI comes from `gastly92/ios-template`:
  `ios-build.yml` and
  `record-snapshots.yml` call its
  `app-ci.yml`, `testflight.yml` its
  `app-upload.yml` and `pages.yml` its
  `app-pages.yml`, pinned to a release
  (`@v2.0.1`), with its
  `.github/scripts` at that release
  (`.ci`, which `.github/setup-ci.sh`
  fetches and `.github/scripts` links to;
  neither is committed). Its docs (e.g.
  `docs/SNAPSHOT-APP.md`,
  `docs/IOS-UPDATES.md`) are this app's
  guides too. A CI or script fix is made
  there and reaches here as a Dependabot
  PR moving every pin to the new release:
  check its CI and the release notes; the
  owner merges. This app turns on the
  shared settings: `ui-tests` and
  `compiled-strings` (the same in both
  callers), and TestFlight's
  `entitlements` and `build-settings`.
  `schema-build.yml` calls the template's
  `app-schema.yml`, which supplies the
  Swift helper only for schema builds.
  `translations.yml` runs the
  shared scripts from `.ci` (the
  template's `actions/ci`), and
  `.github/art/` holds this app's icon
  and header drawing.
- `.github/workflows/ios-build.yml` runs on
  every PR and push to `main` (macOS
  runners: GitHub's `xcode-27` image, as
  App Store Connect refuses builds from
  an older SDK from April 2027; the next
  Xcode comes with a template release,
  and this app's own workflows'
  `runs-on` change with it, listing the
  label in `.github/actionlint.yaml` if
  actionlint doesn't know it). It
  runs in one job, `Build & Test`, on one
  Mac: it generates the project, builds
  the tests once and the Release device
  build, then runs three shards in turn
  on one simulator (`run-tests.sh`:
  `main`, `ui` for the heaviest UI test
  classes, and `localization`), shuts it
  down and merges their results for
  coverage. A retry repeats the whole
  job. (`parallel: true` in both
  `ios-build.yml` and
  `record-snapshots.yml` would give each
  shard its own Mac; One Hundo keeps the
  default, as the account's few Macs
  queue.) A push to `main` with the files
  of a PR (one merged up to date) whose
  run passed `Build & Test` skips the
  tests and Release build: they ran on
  the same files. A docs-only
  PR skips those jobs, so they still run
  on `main` after it. The CI summary
  shows how long building and each shard
  took.
  With `parallel` on, check `main` and
  `ui` stay balanced when adding a slow
  UI test class (the `ui-tests` setting
  in `ios-build.yml` and
  `record-snapshots.yml`).
  Docs-only PRs (`*.md`, `docs/`, `site/`)
  skip the macOS jobs. The `CI Gate` job is
  the single pass/fail check for a PR; keep
  its name stable. Test steps live in
  `.github/scripts/run-tests.sh`.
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
  <id>`. CI's `Screen list` job fails if a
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
  - CI's `String catalog` job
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
  - Before a release, the `Translated
    screens` workflow draws every screen
    in each translation (light and large
    text) for Claude to look over; see
    `docs/RELEASE.md`. Not part of every
    PR's CI, so languages don't add to
    its time.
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
  SwiftLint job runs the same script. It
  lints in Docker with the version the
  template pins (the session start hook
  prepares it).
- Lines max 45 chars, so a diff line fits a
  phone in portrait without wrapping. This
  covers docs, YAML and scripts too: CI's
  `Line length` job runs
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
  `App.start(seeded:)`; `-uiTesting`
  turns off UIKit animations, so a
  long-press never lands on a screen still
  sliding in (it turns into a tap). No
  retries or longer waits in UI tests, with
  one exception: CI's free runners (3
  cores, no GPU) stall now and then, and a
  long-press held during a stall reaches
  the app as a tap. `menuItem` presses
  again only on that sign (menu missing
  and the tap's own screen open, given by
  `ifTapped`), after closing it, up to
  twice (`stallRetries`), and logs
  "Long-press read as a tap" in the CI
  log each time. Any other miss fails.
  The owner wants 100% coverage kept and
  accepts retries like this one: tied to
  a detected stall sign, never blind.
  Likewise `run-tests.sh` runs a shard once
  more only when the UI test runner failed
  to start ("failed to initialize for UI
  testing") and no UI test ran, or the
  simulator dropped out ("Unable to find a
  device") before any test ran (it boots a
  freshly picked one first); it adds a
  warning and a summary line.
  `LocalizationCheck` reads each screen in
  one accessibility snapshot, not element
  by element: hundreds of separate queries
  a screen timed out when a runner
  stalled. Read many elements the same way
  in new UI tests.
  `testLongPressLogsToday` taps first on
  purpose, so this path runs every time.
  `app.focus(field)` does the same for a
  tap lost in a stall: it taps again only
  while the keyboard is missing, logging
  "Tap on a field lost";
  `testCreatePlankInSeconds` skips its
  first tap so that path runs too. Tap
  text fields with it before typing.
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
  jump itself uses `App.jump`, which
  fails if the app was launched instead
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
  in `OneHundoTests/__Snapshots__/`. CI
  records missing ones and commits them to
  the PR branch (pull before pushing
  again), pushing with the snapshot app's
  token so CI runs on the new commit
  (the template's `docs/SNAPSHOT-APP.md`).
  Without the app's secrets (e.g.
  Dependabot PRs) it pushes with CI's
  own token and starts
  the run itself; GitHub then also holds a
  duplicate behind "Approve and run"
  (`action_required` in `actions_list`),
  which needs no approval. Look at the
  images, then push the next real change.
  Deleting images re-records them too.
  After an intended visual change, add
  the `record-snapshots` label to the PR
  to record all of them again; a failed
  comparison uploads `snapshot-diffs`.
  The label starts
  `record-snapshots.yml`, which runs the
  template's `app-ci.yml` with `record`
  and `hold` (the build, the quick checks
  and the `main` shard without UI tests:
  the app's unit and snapshot tests; no
  Release build or Coverage). The `iOS`
  workflow skips labels: a PR shows
  only a workflow's newest run, so a
  label's run hid the push's
  `CI Gate`. Other labels (`lgtm:*`) just
  skip the jobs there. Don't delete
  images in the push the label follows:
  both runs would commit them. Recording
  all fails each snapshot test by design;
  `run-tests.sh` passes the run only when
  nothing else failed. A recording saves
  images only onto the commit it tested;
  a push while the label is on records
  that commit afresh. The label comes off
  when a recording finishes (images
  changed or not) and stays on if it
  fails, so the merge stays held. The
  hold is the PR commit's `Snapshots`
  status (`snapshot-status.sh`): pending
  while the label is on, success once
  it's off. `snapshot-status.yml` sets it
  on every push and on the label's
  events, by calling the template's
  `app-status.yml` pinned to a release
  (as job `Status`), so a fix to it
  comes with the bump PR (on
  `pull_request`: GitHub blocks
  `pull_request_target` on public repos
  by default. A fork's PR gets a
  read-only token, which can't set the
  status: there the caller's `pass` job
  passes a check named `Snapshots`
  instead, which the ruleset takes as it
  takes the status, so a fork's PR
  merges without a bypass; recording
  from a fork isn't supported),
  and the `Release the
  merge` job when a recording ends.
  Pending, not failed, so no run fails
  and GitHub sends no "Run failed" email;
  `CI Gate` doesn't read labels. A push
  with CI's own token starts no run, so
  `save-snapshots.sh` starts CI and sets
  that commit's status itself. Each
  writer reads the labels again after
  writing, so an older read landing last
  can't release a recording. Removing
  the label by hand cancels a recording
  and releases the merge. Job names
  hold no `${{ }}`: GitHub leaves a
  skipped job's name raw, and appends
  matrix values itself.
  `precision: 0.9999` lets only 0.01% of
  pixels differ (~130 on a phone image):
  runners now and then draw up to ~36 a
  shade off, so 1 and 0.99999 were
  flaky. Don't loosen it further: at
  0.99 a changed date format passed.
  Re-record after Xcode, iOS or snapshot
  library updates.
  CI tests on iPhone 17 with the iOS the
  images were drawn on, saved in
  `__Snapshots__/iOS.txt` (`run-tests.sh`
  logs which), so every run matches even
  while GitHub rolls out a new runner
  image. `record-snapshots` draws on the
  newest iOS and saves it. A newer iOS on
  the runner only warns on the PR: move
  to it by adding `record-snapshots`. If
  the saved iOS is gone, the snapshot
  tests fail and say to record again (iOS
  draws system controls, e.g. the date
  picker's format). On `main`, a newer
  iOS opens a PR moving to it, assigned
  to the owner (the template's
  `docs/IOS-UPDATES.md`).
  Tests run in US English and UTC
  whatever the simulator's settings
  (`project.yml` scheme, `App.start`).
- `AppStoreTests` draws the App Store
  screenshots the same way (large and
  medium iPhone sizes and the iPhone
  Duo's inner screen, `Duo`; light,
  `Showcase` data, framed and captioned
  by `Poster`); the listing's text is in
  `docs/APPSTORE.md`, and
  `.github/art/app-header.sh` draws
  the product page header. Update
  both when a pictured screen or a listed
  feature changes. For a submission,
  run `.github/appstore-zip.sh` into the
  scratchpad and send the owner the zip
  (one folder per Media Manager section;
  never commit it).
- CI's `Workflows & scripts` job runs
  actionlint on `.github/workflows/` and
  ShellCheck on every `*.sh`, at the
  versions the template pins; the cloud
  session start hook
  (`.claude/hooks/session-start.sh`) installs
  them, so run both before pushing workflow
  or script changes. Runner labels
  actionlint doesn't know yet go in
  `.github/actionlint.yaml`;
  `runner-labels.sh` fails once it knows
  one, so the entry gets dropped.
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
