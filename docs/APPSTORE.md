# App Store listing

What to fill in on App Store Connect
(written for 1.0, plan step 9d in
`docs/HISTORY.md`). Text to
paste is in the boxes below; each box is
one field. Keep it true to what the app
does, and update it as features change.

## Screenshots

Seven screenshots, in three of Media
Manager's sections (App Store Connect's
[screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications)):

- Medium, 1206 × 2622 (`…-medium.png`):
  "iPhone with Dynamic Island (medium
  display)", under Required. E.g. 17 Pro.
- Large, 1320 × 2868: "iPhone with
  Dynamic Island (large display)", under
  Optional. E.g. 17 Pro Max and Air.
- Duo, 2007 × 2853 (`…-duo.png`): "iPhone
  Duo", under Optional: the inner screen
  (open).

"iPhone Duo" is one section of up to 10
screenshots. It takes the outer screen's
size (1398 × 2034) too, but not seven of
each, so only the inner screen's are
drawn: that's where the Duo differs from
other iPhones.

Duo screenshots are optional until April
2027, then required for apps built with
the iOS 27.1 SDK or later (ours, since
1.1.3); with them, the product page shows
a "made for iPhone Duo" badge. Their
screens are drawn at the inner screen's
own size (669 × 951 points, `Duo` in
`OneHundoTests`), with no Dynamic Island
in the status bar (where the Duo's sits
isn't known). The inner screen hasn't
been seen on a real Duo.

The medium ones are the large ones scaled
down (the shapes differ by 0.07%). Each is a
caption on the icon's violet-to-blue
gradient over the screen in a phone frame
(black bezel, grey rim), with a tidy 9:41
status bar (`Poster`).
They're drawn by `AppStoreTests` from a
month of sample training (`Showcase`), in
light mode (the last in dark), and saved
in
`OneHundoTests/__Snapshots__/AppStoreTests/`.
CI records them like the other snapshots,
so they follow the app's look; re-record
with the `record-snapshots` label.

1. `1-challenge`: Push-ups' screen. "One
   more than last time"
2. `2-calendar`: the month. "Every day you
   trained"
3. `3-list`: the challenge list. "Get to
   100, one day at a time"
4. `4-plan`: a new challenge's plan. "Set
   your goal and pace"
5. `5-log`: logging an attempt. "Log
   what you actually did"
6. `6-goal`: goal reached. "Reach 100,
   then aim higher"
7. `7-dark`: Push-ups' screen in dark
   mode. "Light or dark, your choice"

Search results show only the first three
(the app's page shows all, two or three
at a time), so the first three each show
something different: progress (its
history climbing one a day under "Try 41
today"), the habit (the calendar, which
still reads at thumbnail size) and
variety (the list). The plan screen is a
setup form, so it comes later. The
list's caption repeats the subtitle,
which search shows beside the first one,
so it isn't first.
Captions are in `AppStoreTests.shots`. Each
is a short phrase that adds to the picture
rather than describing it (Apple's
[asset guidance](https://developer.apple.com/app-store/asset-best-practices/)).

## Header

`docs/appstore/header.png` (5244 × 2950),
the product page header on iOS 27 and
later: the icon's ring in glowing white,
"One Hundo" and the subtitle on a
blue-to-purple gradient,
all in the centre so no device crops it.
Drawn by `.github/art/app-header.sh`;
run it again if the subtitle changes.
There's no search results image: without
one, search shows the first three
screenshots.

## Text

Name (30 characters at most):

```
One Hundo
```

Subtitle (30):

```
Get to 100, one day at a time
```

Promotional text (170; can change any
time without a new version):

```
How many push-ups can you do in a row? Start there and work toward 100, one rep at a time. Miss a day? Pick up where you left off.
```

Description:

```
Can you do 100 push-ups in a row? Not yet? One Hundo helps you work up to 100, one small step at a time.

Pick a challenge, test yourself, and choose your goal and pace. Did 8 today? Try 9 next time. If you fall short, your next target builds on what you did, not what you aimed for. Miss a day? Pick up where you left off.

If you add one rep each day, going from 10 push-ups to 100 would take about three months.

• Push-ups, sit-ups and pull-ups, with tips on good form
• Make your own challenge for anything else, like squats or holding a plank, counted as a number, in seconds or in minutes
• Today's target on every challenge, and a ring that fills up as you get closer to your goal
• A chart of your progress and a list of every day you logged
• A calendar showing the days you trained
• A daily reminder at the time you choose, which skips the days you've already logged
• Reach your goal, then set a bigger one
• Syncs through your own iCloud, so your challenges are on all your devices and come back on a new phone

No account, no ads, no tracking. Your progress stays on your iPhone and in your own iCloud.
```

What's New in 1.2.1 (1.1.2, 1.1.3 and
1.2.0 weren't released, so it covers
them too):

```
One Hundo now speaks Korean: on an iPhone set to Korean, the app shows in Korean with nothing to set up. It also fills the iPhone Duo's inner screen. And logging a past day is clearer: the date is written out in full, tapping it opens a calendar, and days from another year show their year.
```

What's New in 1.1.1 (the first App Store
release after 1.0; 1.1.0 was TestFlight
only):

```
Your challenges now sync through your own iCloud: they appear on your other devices and come back after a reinstall or on a new phone. Nothing to set up. To turn it off, go to Settings, your name, iCloud. Plus a new launch screen.
```

Keywords (100, commas, no spaces after
them):

```
push ups,pushups,sit ups,pull ups,plank,workout,fitness,training,reps,calisthenics,exercise,habit
```

## Other fields

- Category: Health & Fitness.
- Support URL:
  https://gastly92.github.io/one-hundo/
- Privacy policy URL:
  https://gastly92.github.io/one-hundo/privacy.html
- Copyright: `2026` and your name.
- Age rating: answer "None" or "No" to
  every question (4+).
- App Privacy: "Data Not Collected" (see
  `site/privacy.html`; Apple's own crash
  reports don't count). iCloud sync
  doesn't change it: the data goes to the
  user's private iCloud database, which
  the developer can't see.
- Price: Free.

## Adding them from an iPhone

Get the pictures first:

1. Ask an agent for the screenshots
   zip. It runs `.github/appstore-zip.sh`
   and sends the zip it makes
   (`appstore-screenshots-<version>.zip`):
   a folder for each section ("1 Medium
   (required)", "2 Large", "3 iPhone
   Duo"), each with `1-challenge.png` to
   `7-dark.png`, checked to be the
   section's size. Don't commit it.
2. Save it to Files and tap it to unzip.
3. If the header changed, save
   `docs/appstore/header.png` from GitHub
   (Raw, long-press, Save to Photos).

Then the version page (Apps → One Hundo →
iOS App Version, "Prepare for
Submission"; for an update, add the
version with + next to iOS App first).
Tap Save now and then.

1. Screenshots: tap "View All Sizes in
   Media Manager". An update starts with
   the last version's screenshots: remove
   them from every size first, or the new
   order mixes with the old. Under
   Required, in
   "iPhone with Dynamic Island (medium
   display)", tap Upload, then Browse
   (Files), and add the "1 Medium
   (required)" folder's seven one at a
   time, 1 to 7, each after the last has
   finished: picked together, they land
   in the order they finish uploading.
   Check the first three: search shows
   only those.
2. Under Optional, open "iPhone with
   Dynamic Island (large display)" and
   add the "2 Large" folder's seven the
   same way. Then open "iPhone Duo" and
   add the "3 iPhone Duo" folder's seven
   (required from April 2027). Leave the
   other sections ("iPhone with Face ID",
   "iPhone with Home Button") empty:
   Apple scales ours for those iPhones.
   The header isn't in
   Media Manager: if the version page
   shows "Header and Search Results",
   it goes on that Header tab (optional).
3. Promotional Text, Description,
   Keywords: paste from the boxes above
   (each box on GitHub has a copy
   button). For an update, also paste
   "What's New in This Version" (Apple
   requires it) from this version's box
   above (now 1.2.1's).
4. Support URL as above; leave Marketing
   URL empty.
5. Version: the app's, exactly
   (`MARKETING_VERSION` in `project.yml`).
6. Copyright: `2026` and your name.
7. Leave Routing App Coverage, App Clip,
   iMessage App and Game Center empty.
8. Build: once that version's build is
   in TestFlight, tap + and pick it.
9. App Review Information: untick
   "Sign-in required" (the app has no
   accounts), add your contact details
   (only Apple sees them), and paste the
   notes below.
10. Release: either. "Automatically
    release this version" (as for 1.1.1
    and 1.2.1) goes live once Apple
    approves; "Manually release this
    version" lets you choose the day.
    "Phased Release for Automatic
    Updates" can stay off for a small
    update: it spreads automatic updates
    over 7 days, to catch a bug before
    every phone has it.
11. Save. "Add for Review" comes last,
    with the build attached.

The other fields (category, age rating,
price, App Privacy and the privacy policy
URL) are under Distribution at the top,
on the App Information, Pricing and
Availability, and App Privacy pages.

Notes for App Review:

```
No account or sign-in. Tap "Start your first challenge", pick Push-ups, enter how many you can do, set a goal and tap Start. Tap the card to see its screen and log an attempt; long-press a card for a quick menu. Daily reminders are optional local notifications. Data syncs through the user's private iCloud database (CloudKit); with iCloud off it works on the device alone. The app collects no data.
```

## First review (Guideline 2.1)

App Review asked new developer accounts
for more information before approving
1.0: a screen recording on a physical
device (starting from launch, showing
the typical flow) and the answers below.
They went in a reply in App Store
Connect and in the App Review Notes
field, so later reviewers see them.
Approved in late October 2026. Keep
them true as the app changes.

```
1. A screen recording demonstrating typical user flow is attached. This app does not require accounts or a log-in flow. Users can't generate content or interact with other users. This app is free and does not require payment to access any content.
2. In this app, users start challenges, like push-ups and sit-ups challenges, and try to reach the ability to do 100 in a row. When users start a challenge, the app lets them configure a goal number, which is 100 by default. Then they pick a daily increment, like 1. So if they can do 5 in a row the first day, the app will encourage them to try 6 tomorrow. The app lets users pick when they get notified to try the challenge daily. The target audience of this app is anyone who wants to challenge themselves to be able to do many iterations of an exercise in a row, as well as general fitness users who want to track fitness goals. The out of box notes and health apps that come with an iPhone don't have a way to track a challenge daily over the course of a few months. Nor do they have a mechanism for viewing history and getting daily notifications to try out their challenge. The app solves this tracking problem, and provides additional value by allowing users to configure and track custom challenges as well.
3. No log in credentials are required to use this app. When starting the app for the first time, an introductory welcome screen is displayed that provides instructions for getting started. From there, a user configures their first challenge through a simple input flow.
4. This app doesn't utilize or depend on any external services, tools, or platforms.
5. This app functions the same across all regions.
6. This app doesn't operate in a highly regulated industry and does not include protected third party material.
```
