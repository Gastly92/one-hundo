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
checked here, once per release, so CI
time doesn't grow with each language.

1. Run the `Translated screens` workflow
   (`.github/workflows/translations.yml`)
   on the release commit. It draws every
   screen in each language the String
   Catalog has besides English, in light
   and large text, and uploads them as the
   `screens` artifact (a folder per
   language). It takes about 6 minutes a
   language, plus the build.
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
3. Fix what's off in a PR (wording in
   `OneHundo/Localizable.xcstrings`,
   layout in the view), then run the
   workflow again to check.
4. Translations are a best effort; send
   anything uncertain to a native
   speaker.
