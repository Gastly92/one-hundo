# What One Hundo is

One Hundo is a daily tracker for fitness
challenges, where the goal is to do a lot of
one exercise in a single set. The classic
example: 100 push-ups in one go.

You start from whatever you can do today, and
the app moves you toward your goal one small
step a day.

## How a challenge works

1. **Start a challenge.** Pick one, e.g.
   Push-ups.
2. **Test yourself.** The app asks how many
   you can do in one go today. Say that's 5.
   This is your starting point.
3. **Set a goal.** Defaults to 100; you can
   change it.
4. **Train daily.** Each day the app suggests
   a target: your last result plus the daily
   increment (default 1). Did 5 yesterday?
   Try for 6 today.
5. **Log your attempt.** Enter how many you
   actually did. That becomes the new
   baseline for tomorrow's target.
6. **Track progress.** The challenge shows
   how far you are from start to goal, e.g.
   "6 / 100", with a progress bar and your
   history.

## Entering and saving numbers

Clearing a count or goal disables the next
action until you enter a number, step it up
or choose a goal preset. You can enter zero
for a test or attempt.

If a change fails to save, the app keeps
the draft and offers Retry or Cancel. A
failed deletion leaves the record in place.
Results appear only after a successful save.

## Daily reminders

The app can send a phone notification each
day to remind you to try your challenges,
e.g. "Push-ups: try for 6 today." You choose
the time, and can turn reminders off per
challenge. Once you've logged a day, that
day's reminder doesn't come, even if you
logged it on another device. Reminder
settings sync like the rest, so they're
the same on every device.

Notification permission is local. When
blocked, the Challenges list shows **Open
Settings** if any active run has reminders
on. The same warning appears by enabled
reminders in setup and Settings. Returning
from iOS Settings refreshes permission
without changing the synced preference.

## Challenges

**Built-in challenges** come ready to start,
for example:

- Push-ups
- Sit-ups
- Pull-ups

Each built-in challenge has tips, and images
where helpful, explaining good form and
common mistakes.

**Custom challenges** let you track anything
else. You name it, pick a unit (reps,
seconds, or minutes) and a color, give it a
starting count and a goal, and it works like
the built-in ones (no form tips).

## Look

- App icon: a ring with "100" inside, a
  neon ring (light blue into purple)
  glowing on black. It's the same in
  light and dark mode (1.2.2; before, a
  white ring on the gradient was the
  default, which iOS shows even in dark
  mode unless dark icons are turned on
  in the Home Screen's settings). A gray
  tinted version is colored by iOS.
- Accent (buttons, today in the calendar):
  a neon violet, deeper in light mode so
  white text on it stays readable.
- Each challenge keeps its own color.

## Languages

English and, from 1.2.1, Korean (a best
effort, to be checked by native
speakers). iOS picks the app's language
from the phone's preferred languages; an
iPhone set to Korean shows the app in
Korean with nothing to set up, and
Settings > One Hundo > Language picks
another one for this app alone. Dates
and numbers follow the phone's region.
Built-in challenges' names follow the
language shown; a custom challenge keeps
the name typed. The app's name stays
"One Hundo", and the App Store listing
is in English only. Before each
release, the translated screens are
looked over (`docs/RELEASE.md`).

## iPhone Duo

Apps built with Xcode 27.1 or later fill
the iPhone Duo's inner screen (older
builds show with black borders); One
Hundo is from 1.1.3. Closed, iOS puts
the status bar and tab bar in a column
down the right side of the outer
screen. The App Store screenshots
show the inner screen (App Store
Connect's one Duo section takes up to
10; `docs/APPSTORE.md`), and the snapshots
draw every screen on the inner one. How
iOS shows the portrait-only app on the
inner screen hasn't been seen on a real
Duo (the simulator's inner screen stayed
dark on CI); check it when one is at
hand.

## Screens

The app has two tabs at the bottom:
**Challenges** and **Calendar**.

### Challenge list (Challenges tab)

- A grid of challenge cards, 2 columns,
  scrolling down as far as you have cards.
- Above the cards, how many are done today:
  "2 of 4 challenges done today". It counts
  active challenges only, and hides when
  there are none.
- An **Add challenge** tile, the last card in
  the grid and quieter than the others,
  opens Add challenge. The title bar stays
  plain.
- First launch, with no challenges yet: a
  welcome that explains the idea in three
  steps (test yourself, do one more each day,
  reach 100) and a big "Start your first
  challenge" button that opens Add challenge.

### Challenge card

- The challenge's shape, then its name,
  e.g. "● Push-ups". Challenges are told
  apart by name and shape, never by color
  alone (color-blind friendly); color is an
  extra cue. Built-ins have fixed shapes:
  Push-ups a circle, Sit-ups a square,
  Pull-ups a triangle.
- Today's target, large: "Try 6 today", or
  "Done: 6" with a checkmark once logged
  today. On the day you start, your test
  counts: "Done: 5" until tomorrow.
- Progress toward the goal: "6 / 100" with a
  progress bar.
- Tapping the card opens the challenge
  screen.
- Long-pressing the card opens a menu: **Log
  attempt** (or **Edit today**) and **Delete
  challenge**, with a confirmation.

### Add challenge (sheet)

The first step of starting a challenge. A
list of choices:

- Each built-in challenge, with its name and
  a one-line description. Built-ins you're
  currently doing are shown greyed out with
  "In progress" while any run is active.
  Once all runs are complete, you can start
  a fresh run with its own history. Custom
  challenges have no such limit.
- **Custom challenge** at the bottom, which
  opens the custom challenge form.

Picking a built-in goes to the enroll flow.

### Enroll flow

A short step-by-step flow (a few pages in the
same sheet, with Back/Next). Four segments
and "Step 1 of 4" show where you are. Back
keeps what you entered. **Cancel**, on every
step, closes the sheet and creates nothing:

1. **Intro**: the challenge name and its
   form tips (open; how it's done, then
   the tips; images to come), so you
   warm up with good form before testing
   yourself.
2. **Test yourself**: "How many push-ups can
   you do in one go?" A number entry with − /
   + buttons and a number pad. This is your
   starting count.
3. **Set your plan** (goal and pace):
   - Goal: number entry, defaulting to 100
     (must be above the starting count), with
     quick buttons for 50, 100, 150, and 200.
   - Daily increase: "1 more each day", with
     − / + (1 to 10).
   - A preview: "5 Today → 6 Tomorrow → 100
     Goal" and "At this pace you'd hit 100 in
     about 95 days."
4. **Reminder**: a toggle (on by default) and
   a time picker (default 6:00 PM). Starting
   a challenge with a reminder on asks for
   notification permission the first time.
5. **Start** button: saves the challenge with
   today's test as its first attempt, and
   returns to the list with the new card.

### Custom challenge form

Opened from Add challenge. One scrolling
form, with **Cancel** as in the enroll flow:

- **Name** (required), e.g. "Plank" or
  "Burpees".
- **Unit**: picker of reps, seconds, or
  minutes (default reps). The unit is used in
  labels, e.g. "Try 46 seconds today". Higher
  is always better.
  Pick it here: once the challenge starts
  its unit is fixed, as the test, goal and
  history are counted in it.
- **Test yourself**: the starting count
  (today's test, default 1).
- Then the same fields as the enroll flow:
  goal (default 100, with quick buttons),
  daily increase (default 1), and reminder.
- **Icon**, last as it's optional: color
  swatches (violet, the app's accent, by
  default), then shapes drawn in that color
  (circle, square, triangle, diamond, star
  or hexagon; star by default). The picked
  icon shows next to the header, and a note
  says it marks the challenge in the list
  and calendar.
- **Start** button at the bottom, enabled
  once the name is filled in and the goal is
  above the starting count. Like the enroll
  flow, the test is the first attempt.

### Challenge screen

Opened from a card or from the calendar.

- **Header**: name and a large progress ring
  showing current / goal, labeled "Latest
  result" ("Starting point" with an empty
  history), with the unit for a timed
  challenge. Below it, small stats:
  personal best and days logged.
- **Today**: today's target and a big **Log
  attempt** button. If already logged today,
  it shows your count and tomorrow's target
  ("Try 12 tomorrow"), and the button
  becomes **Edit today**.
- **History**: a list of attempts (date and
  count), newest first. Tap an attempt to
  edit it; swipe left or long-press to delete
  it.
- **Progress**: a line chart of your counts
  over time, below the history.
- **Form tips** (built-ins only): "Good
  form", closed until tapped (images to
  come).
- **Settings** (the gear in the top bar, a
  sheet with Cancel and Save): edit goal,
  daily increase, reminder, and for custom
  challenges name and icon (last, as in
  the form). A custom challenge's unit
  shows but can't change, so 45 seconds
  never turns into 45 minutes.
  Under
  the goal, the pace ("At this pace you'd
  hit 150 in about 140 days"). A red
  **Delete challenge** button at the
  bottom, with a confirmation.
  - The goal can be raised or lowered at any
    time. Raising it above your current
    count reopens a completed run. Other
    settings keep the completion date.
    Lowering the goal to your current count
    or below completes an active run, if
    that count was logged. With an empty
    history the note says e.g. "Log 45 to
    reach this goal." A
    successful save shows the goal reached
    celebration once, without adding an
    attempt or claiming a personal best.

### Log attempt (sheet)

- The challenge's name and the picked
  day's target ("Target 11"; none for the
  start day's test).
- "How many push-ups did you do?" ("How
  many did you do?" for a custom one, "How
  long did you go?" for a timed one) with
  the number entry, prefilled with today's
  target. A caption says to tap the number
  to type.
- Date: today by default, written out
  ("Thursday, January 15"); tapping it
  opens a calendar to log a past day, and
  tapping again closes it. (1.1.2) The
  whole row takes the tap; the gap beside
  a short day took none. (1.5.1)
- Days read the same way everywhere (this
  sheet, History, a calendar day), in the
  phone's region format, with the year
  added for a day in another year. (1.1.2)
- **Save**, a wide button at the bottom
  or above the keyboard, logs one attempt
  per challenge per day. Picking an
  occupied day for a new log shows the
  date and both values.
  **Replace** updates that entry. Cancel
  keeps the old one. Picking an unused day
  restores **Save**.
- Editing an attempt (swipe in History, or
  **Edit today**) opens the same sheet with
  its count; the date stays fixed.
- Hitting or beating the target shows a small
  celebration; falling short shows an
  encouraging message ("Every bit
  counts!"). Both show the next target
  ("Next time, try for 7", or "4 logged.
  Aim for 5 next time.").
- Beating your highest count ever for this
  challenge (including your starting test,
  as last corrected)
  adds a "New personal best!" badge to the
  celebration, and "You started at 5."
- Passing 25%, 50% or 75% of the goal for
  the first time changes the title to "A
  quarter of the way!", "Halfway there!"
  or "Three quarters there!". It's judged
  from your best before that log and the
  current goal. Passing one again after a
  correction shows it again.

### Goal reached

When an attempt reaches the goal (or the goal
is lowered to your current count): a
full-screen celebration with confetti (not
with Reduce Motion on) and a success haptic,
the same for every goal, then two choices:

- **Set a new goal**: back to Goal and pace,
  defaulting to a higher goal (e.g. 150 after
  100). **Start new goal** continues the
  challenge from your current count.
- **Done**: the card moves to a "Completed"
  section at the bottom of the list, saying
  e.g. "Reached 100" and the day it was
  reached (no "logged today" checkmark), so
  a restarted built-in's runs are told
  apart and both kept. Its challenge screen
  stays viewable (history, chart) and has a
  **Set a new goal** button (Cancel leaves
  it completed), which moves it back to the
  active list.
- A win stands only while an entry in the
  history reaches the goal (the starting
  test is an entry; with none left there
  is no win, whatever the starting
  count). Editing an
  entry up to the goal on a challenge
  already won keeps its date. Editing the
  winning entry
  below the goal, or deleting it, moves
  the challenge back to the active list
  with its reminders, unless another entry
  still reaches the goal. No message says
  so. Only a correction on this device
  does this; the change then syncs.
- Reopening a run leaves any other active
  runs alone, even for the same built-in.
  Each keeps its own history, goal and
  reminders. Finishing one only completes
  that run.

### Calendar (Calendar tab)

- A month calendar you can swipe between
  months (or use the arrows), up to the
  current month; days with logged attempts
  show a marker (one per challenge: its
  icon, up to 3) on a tile. Below the
  month: how many days were logged ("4
  days logged") and which challenge each
  marker is. A month
  with nothing logged says so, and what
  the markers mean. Away from the current
  month, Today jumps back to it.
- Tap a marked day to open the day view:
  each challenge you logged that day with
  its count, and whether you hit that
  day's target ("Hit the target of 6." /
  "The target was 7."). A challenge's
  first day shows "Started this challenge".
- Tap a challenge in the day view to open its
  challenge screen.

## Rules

- **Missed days are fine.** The target stays
  the same until you log again. There are no
  streaks to break; the challenge screen
  shows "days logged" instead.
- **Fell short?** The next target is what you
  actually did plus the increment. Did 4 when
  the target was 6? Try for 5 next time.

## Data

How sync works inside, and what was
learned building it: `docs/ICLOUD.md`.

- Stored on the phone, and synced through
  your own iCloud (from 1.1), so challenges
  appear on your other devices and come
  back after a reinstall. No account or
  server of ours: it's iCloud's private
  database, which only you can see.
- iCloud is on for the app by default; turn
  it off in iOS Settings (your name →
  iCloud). There's no switch in the app.
  Without iCloud (signed out, off, or
  full) the app works on the phone alone.
- The same challenge or day arriving twice
  (two devices, a restored backup) is
  merged: one copy of each challenge with
  all its days, and one attempt a day, the
  last logged.
- First launch with no challenges on the
  phone: the launch screen's logo stays
  while the app asks iCloud whether this
  account has used One Hundo (at most
  3 s). A new user, or no answer
  (offline, signed out): the welcome
  screen, no message. A returning user (a
  reinstall, a new device): the logo
  stays until iCloud's first import
  brings their challenges, so they aren't
  invited to start over. After 4 s, the
  welcome screen with a quiet note that
  it's still checking iCloud (up to
  30 s); a "yes" after the logo's 3 s
  adds the note too.
- The launch screen shows the app's ring
  and "100": in light mode in white on a
  blue-to-purple gradient filling the
  screen, in dark mode as the icon
  on black.
  Challenges that arrive replace it.
  (1.1.1)
- Saved with SwiftData in the app's normal
  storage, which iCloud Backup includes
  automatically. Restoring a phone from
  backup brings your challenges back. Don't
  put user data in `Caches` or `tmp`, or mark
  it excluded from backup, since iCloud
  Backup skips those.
- No analytics or tracking in the app: it
  collects nothing. Crash reports and usage
  numbers come from Apple (App Store
  Connect), only from people who share
  analytics with developers in iOS
  Settings.

## Later

Not started, and not promised:

- **Form tip pictures**: waiting on
  artwork from the maintainer. Apple has
  no push-up, sit-up or pull-up symbol.
  The written tips must still read without
  them, in light, dark and large text.
- **Chart first on the challenge screen**:
  the chart above a short history with
  **See all**. Deferred, as it needs a new
  screen, and editing and deleting must
  stay within reach.
