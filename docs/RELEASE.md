# Release checklist

Before sending a version to App Review
(the App Store steps themselves are in
`docs/APPSTORE.md`).

## Translations

Every PR's CI already checks that each
string has a translation in every
language with matching placeholders
(`check-strings.py`, `compiled-strings.py`).
How the translations look on screen is
checked from pictures the template's CI
draws (its `docs/LANGUAGES.md`): the last
step of `Build & Test`, `Translated
screens`, draws every screen in each
language the String Catalog has besides
English, in every look, and uploads them
as the run's `screens` artifact (a folder
per language). It runs in a PR that
changes the catalog and in an `iOS` run
started by hand; other runs skip it, so
CI time doesn't grow with each language.
Nothing in this repo is needed for it.

1. In a PR that changes the catalog, use
   that PR's run. Before a release, start
   the `iOS` workflow by hand on the
   release commit (Actions → iOS → Run
   workflow).
2. Claude downloads the artifact and looks
   at every image for:
   - text cut off, overlapping, or
     wrapping mid-word;
   - English left on screen (a string
     missing from the catalog);
   - a translation that reads oddly in
     context (wrong word for a button,
     odd tone, a number or name in the
     wrong place).
3. Fix what's off in a PR. A wording fix
   (`OneHundo/Localizable.xcstrings`)
   changes the catalog, so that PR's run
   draws them again. A layout fix in a
   view doesn't, so its run draws
   nothing: start `iOS` by hand on that
   branch and look at its `screens`.
4. Translations are a best effort; send
   anything uncertain to a native
   speaker.
