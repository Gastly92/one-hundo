# One Hundo

A daily tracker for fitness challenges like
100 push-ups in one go, built entirely from a
phone with Claude Code and GitHub Actions.
[On the App Store](https://apps.apple.com/app/id6818800020).
See [docs/PRODUCT.md](docs/PRODUCT.md) for
what the app does.

CI is `.github/workflows/ios-build.yml`,
which calls the shared workflows of
[Gastly92/ios-template](https://github.com/Gastly92/ios-template)
at a pinned release. On a macOS runner it
builds the app and runs the unit tests in
`OneHundoTests/` and the UI tests in
`OneHundoUITests/`. A docs-only PR skips
that; a push to `main` follows the pinned
template's reuse policy (its
`docs/CI-REUSE.md`). The `CI Gate` check
shows whether a PR passed. Details:
[AGENTS.md](AGENTS.md), "Building".

To install on a real iPhone, run the
**TestFlight** workflow (Actions → TestFlight
→ Run workflow). One-time setup:
[docs/TESTFLIGHT.md](docs/TESTFLIGHT.md).

The Xcode project is generated from
`project.yml` by XcodeGen; don't commit a
`.xcodeproj`.
