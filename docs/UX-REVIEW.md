# One Hundo UX review and implementation plan

**Status** — All seven A items are merged
(A2 in 1.2.5, A4 in 1.2.6). Neither is
on TestFlight yet, so their device checks
are open. B and C remain, planned as
three PRs under [Plan for the remaining
work](#plan-for-the-remaining-work). See
[PRODUCT.md][1] for current behavior.

The original audit used [cf0a670][2] and
[saved screens][3] in light, dark, large
text and Duo layouts. Device results below
came from later TestFlight builds.

## Verification so far

- [PR #153][18] · 1.2.3 (34) — A1 and A5.
  The device checklist passed. Automated
  tests cover injected save failures.
- [PR #156][19] · [1.2.4 (35)][20] — A3,
  A6 and A7. All device checks in the
  test plan passed, including relaunch,
  dark mode and large text. [CI][21]
  passed on the reviewed head.
- [ ] Check VoiceOver and denial at the
  first permission prompt on device. The
  build 35 checklist covered switching
  access off and on in Settings.

## How to pick this up

1. Reviewers can cite the IDs below,
   challenge the evidence and mark proposals
   **accept**, **revise** or **defer** with a
   reason.
2. On the latest main, reproduce the selected
   items. Follow the three PRs planned
   below. They group changes to conserve
   CI.
3. In each implementation PR, list covered
   IDs, test evidence and remaining
   decisions. Link the PR here, update
   [PRODUCT.md][4] for shipped behavior and
   follow [WORKFLOW.md][5]. Keep deferred
   items visible.

Preserve the two tabs, violet accent,
progress rings, shape and color markers,
single-column cards at large sizes and
forgiving missed days. Keep the one-set goal
clear and support goals other than 100.

## Plan for the remaining work

B and C ship as three PRs. Section A is
done. Each PR changes how screens look, so
it costs Mac time twice a push: once to
record the snapshots, once for the full
suite on them. The rules below keep that
to one push a PR where review allows.

| PR | Items | Screens |
| --- | --- | --- |
| 1 | B2, B3, copy for those screens | Challenge detail, logging, results |
| 2 | B1, B4, the remaining copy | Dashboard, enrollment, custom form |
| 3 | C1, C2, C3 | Calendar, form tips, celebrations |

Take them in this order. PR 1 covers the
flow used every day. PR 3 waits on the
most decisions.

### Rules for each PR

- **Decide first, push once.** Put the
  PR's open decisions below to the
  maintainer and record the answers here
  before any push. [PR #159][25] ran the
  full suite three times because one
  decision arrived during review.
- **Label, then push.** Open the PR from a
  docs commit, add `record-snapshots`,
  then push the code, as [PR #158][24]
  did. Look at every recorded image in
  CI's commit.
- **One push a review round.** Answer every
  finding of a round in a single push.
- **No docs-only pushes to a tested PR.**
  Carry doc fixes in the next code push or
  the next PR.
- **In the PR**, list the IDs covered, the
  decisions taken, test evidence and what
  is still unverified. Update
  [PRODUCT.md][4], this file and, where a
  pictured screen changes,
  `docs/APPSTORE.md` and the App Store
  screenshots.
- **Version.** These are new behavior, so
  each PR takes a minor version, starting
  at 1.3.0.

### TestFlight

One upload covers several PRs. Upload
after PR 1 merges, which also puts 1.2.5
and 1.2.6 on the phone. Then do the open
device checks together: A2, A4 (one and
two devices), A6's first prompt and PR 1's
own. Upload again after PR 3, or after
PR 2 if the maintainer wants it sooner.

### Decisions to settle

Each blocks the PR it is listed under.
Recommendations are Claude's. Mark each
**accept**, **revise** or **defer**.

#### PR 1 — detail and logging

- [ ] **D1 Save position** (B3). Keep Save
  in the top bar, or move it to a full
  width button above the keyboard with
  Cancel left in the bar. Recommended —
  the bottom button. The top corner is a
  long reach with one hand.
- [ ] **D2 Hit target shortcut** (B3). Add
  a one-tap "Hit target", or not.
  Recommended — not. The target is already
  prefilled, so Save logs it, and a second
  button invites accidental logs.
- [ ] **D3 Logging header** (B3). Name the
  challenge and the day's target on the
  sheet, e.g. "Push-ups" with "Target 11".
  Recommended — accept. Nothing on the
  sheet says which challenge or what the
  prefilled number is.
- [ ] **D4 Typing hint** (B3). How to show
  the number can be typed. Options — a
  caption under it ("Tap the number to
  type"), or open the keyboard at once.
  Recommended — the caption. An open
  keyboard hides the date row and suits
  small steps less.
- [ ] **D5 Detail layout** (B2). Move the
  chart above a three-row history with
  **See all**, or keep the full history
  first. Recommended — defer. See all
  needs a new screen, and edit and delete
  must stay within reach. Relabel the ring
  and show tomorrow's target now.
- [ ] **D6 Gesture teaching** (B2). Teach
  swipe and long-press once, or not.
  Recommended — a one-line footer under
  the history, not a one-time tip. A tip
  needs stored state and a reset for
  tests.
- [ ] **D7 Copy for these screens.** From
  the table under B — "Try 11 today",
  "Done: 20", "How many did you do?" (both
  rows), "Good effort!", the missed-target
  message and "Keep going". Recommended —
  accept the question naming the
  challenge, with "How long did you go?"
  for timed ones, the missed-target
  message and "Start new goal". Keep "Try
  11 today" and "Done: 20", which read
  well on a card at a glance.
  Revise "Every rep counts!" to wording
  that also fits timed challenges.

#### PR 2 — dashboard and enrollment

- [ ] **D8 Dashboard summary** (B1). Show
  "2 of 4 challenges done today" above the
  cards, counting active challenges only,
  or not. Recommended — accept, hidden
  with no active challenge.
- [ ] **D9 Logged cards** (B1). How a
  logged card differs beyond color. It
  already shows a checkmark. Recommended —
  keep the checkmark and strengthen the
  progress text and bar. Skip a new
  badge.
- [ ] **D10 Add card** (B1). Soften the
  dashed Add card, or leave it.
  Recommended — soften once there is at
  least one challenge. Keep it prominent
  on an empty list.
- [ ] **D11 Enrollment progress** (B4).
  Four progress segments with a spoken
  step count and a visible Cancel on every
  step. Recommended — accept.
- [ ] **D12 Onboarding copy.** The first
  six rows of the table under B and "Daily
  step". Recommended — accept "Start
  wherever you are.", "Create your own
  challenge." and "Daily increase". Keep
  a line that says how the daily increase
  works, which "Build your strength"
  drops.

#### PR 3 — calendar, tips, celebrations

- [ ] **D13 Calendar** (C1). A marker
  legend and a monthly summary such as
  "4 days logged". Recommended — accept
  both, with a hint on empty months.
- [ ] **D14 Form tip art** (C2). Who draws
  the exercise illustrations. Nothing
  here can draw them well. Recommended —
  defer the art. Ship the concise
  descriptions now and add images when
  the maintainer supplies them.
- [ ] **D15 Milestones** (C3). Celebrate
  25%, 50% and 75%, and how to remember
  them. Recommended — accept, with no new
  stored state. A log that crosses a
  milestone, judged from the best before
  it, shows it on that result screen.
  Storing "seen" flags needs a schema
  version and a CloudKit deploy.
- [ ] **D16 Repeats** (C3). What an edit
  down and up again, or a new goal, does.
  Recommended — milestones follow the
  current goal, and crossing one again
  after a correction shows it again. Rare,
  and harmless next to stored state.
- [ ] **D17 Reaching 100** (C3). A special
  celebration at 100, or the same one for
  every goal. Recommended — the same one,
  so custom goals are celebrated equally.

## A. Protect the user's record

### A1. Invalid numeric input

- [x] [NumberEntry][6] blocks submission
  when [NumberText][7] has no valid value.
  Clearing a prefilled count cannot submit
  the old number. Explicit zero still works
  for tests and attempts.

### A2. Changing units relabels history

Decided 2026-12-27 — lock the unit, as
recommended. Conversion with a preview was
set aside: it needs rounding rules, and
nobody has asked for it.

- [x] [ChallengeDraft.apply][8] no longer
  changes the unit. Every challenge starts
  with its test logged, so the unit is
  fixed from the start. Settings show it
  with a note in place of the picker
  (`customSettings`). The form for a new
  custom challenge still picks it.
  [PR #158][24], 1.2.5.
- [ ] On device, open a timed custom
  challenge's Settings. Check the unit and
  note with VoiceOver and at the largest
  text size. Rename it, save and confirm
  history, best and goal keep their unit.

### A3. Completion changes in Settings

- [x] Finish at 100, then raise the goal
  to 150 in [Settings][9]. Match **Set a
  new goal** by reopening that run. Keep
  the win date on unrelated saves and when
  the raised goal is already met.
- [x] Lowering a goal to the current count
  or below completes an active run. Show
  the celebration only after saving.

### A4. Correcting the winning entry

**Decided** by the maintainer on
2026-12-27, reviewed and merged in
[PR #159][25] (1.2.6).

> A win stands only while an entry
> reaches the goal. When a correction on
> this device leaves none, the challenge
> is active again.

The logged entries are the evidence. The
starting test is one of them and is
corrected like any other. The stored
starting count is no evidence, even with
no entries left. It still sets the next
target. Nothing new is stored and nothing
new syncs. No schema version, migration
or CloudKit deploy.

In review ([PR #159][25]) Dot
accepted reopening on a correction, the
kept win date, no confirmation dialog and
no check on incoming iCloud data. Its two
findings were fixed: the starting count
no longer keeps a win, and a qualifying
edit no longer moves the date.

Decided by the maintainer on 2026-12-27,
relayed by Dot on the PR — **reopen when
the last entry is deleted**, chosen over
keeping the win on the starting count.
Settings follow the same rule: with an
empty history, lowering the goal to the
starting count completes nothing, and the
note under the goal says to log it.

| Correction | Result |
| --- | --- |
| Edit the only 100 to 90 | Reopens |
| Delete the only 100 | Reopens |
| Another entry is at the goal | Stays won, same date |
| Goal lowered to the count, entry kept | Stays won |
| Goal lowered, then that entry cut below it | Reopens |
| Old goal's entry deleted after a new goal's win | Stays won |
| Starting test edited below the goal | Reopens |
| Every entry deleted, goal at or below the starting count | Reopens |
| Empty history, goal lowered to the starting count | Not completed |
| Another day edited up to the goal | Stays won, same date |

What the rule leaves out, on purpose:

- **No message.** The challenge moves back
  to the active list with its ring,
  target and reminders. No alert or
  confirmation says the win was taken
  back.
- **The win date never moves.** If the
  winning entry goes and another still
  qualifies, the date stays. Editing
  another day up to the goal keeps it
  too. Only a new win sets a date.
- **An empty history has no win.** Delete
  every entry and the card reads e.g.
  "45 / 45" with "Try 45 today", still
  active. Logging 45 wins it again.
- **Nothing completes by itself.** Only
  logging or a goal change in Settings
  completes a challenge.
- **Never on what iCloud brings in.** A
  sync can deliver a challenge before its
  attempts. Checking then could clear a
  real win and sync that to every device.
  This is a risk not ruled out, not one
  seen. The correcting device clears the
  win and that syncs like any other field.
- **Old data stays as it is.** A win whose
  entry was deleted before this version
  stays won until the next correction.

Alternatives set aside:

- **A win is permanent.** Simplest, but
  the list would say "Reached 100" with no
  100 in the history.
- **Store the evidence** (which entry or
  goal change won). Covers every sync
  order, at the cost of a schema version
  and a CloudKit deploy.

- [x] [Recording][10] and
  [history deletion][11] apply the rule.
  [Correction tests][26] cover each row
  above, a backdated win and agreement of
  the card, reminders and history after a
  reload. A UI test deletes the winning
  entry on `completedDetail`. 1.2.6.
- [ ] On device, finish a challenge, then
  delete the winning entry. Check the
  card, ring, Today row and reminders.
  Repeat by editing it below the goal.

#### A3/A4. Separate runs and iCloud

- [x] Allow explicit reopening even with
  another active run. This preserves the
  existing **Set a new goal** behavior.
  [AddChallengeView][15] still blocks a
  fresh start while any run is active.
  Independent runs keep schema V2 simple.
  No archive state, automatic queue or
  schema migration is needed.
  [Run tests][23] cover both goal entry
  points, independent histories and
  reminder schedules after reload.
  [Duplicates][16] groups by ID, then by
  day within a run. [SyncWatcher][17]
  merges and plans reminders. Automatic
  reopening after corrections remains A4.
- [ ] Two gaps remain across devices.
  Neither loses an entry. How often they
  happen is unknown until the device
  checks.
  One — two devices log 100 and 90 for
  the same day, and merging keeps the 90
  with the win still set. Two — one
  device deletes the winning 100 while
  another, offline, logs a different 100.
  If "reopened" arrives last, the
  challenge is active with a 100 in it
  until the next qualifying log. Closing
  either means checking wins after sync,
  which needs the stored evidence set
  aside under A4. Revisit if either shows
  up on real devices.
- [ ] On two devices, correct a win on one
  and confirm the other agrees after sync
  and relaunch, including the two-run
  case.

### A5. Failed saves

- [x] [Logging][12] shows results only
  after saving. A failed save preserves the
  draft for Retry or Cancel. [Save tests][22]
  cover rollback and retry across creation,
  logging, edits, goal changes and deletion.

### A6. Blocked reminders

- [x] Read [device permission][13] after
  scheduling and on return. Explain denied
  access and offer **Open Settings**. Keep
  the synced preference unchanged. Cover
  permission changes with a fake hub.
- [x] On device, turning notifications off
  showed the warning. **Open Settings**
  worked. Re-enabling access cleared the
  warning on return and kept preferences.

### A7. Replacing a past result

- [x] In [logReplace][14], show the date,
  old value and new value together. Use
  **Replace** for a collision. Keep **Save**
  for ordinary edits and new days.
- [x] On device, switching to an unused
  date restored Save. Switching back and
  cancelling kept 20. Replace left a single
  entry of 16.

## B. Make everyday actions clearer

These are design proposals. Compare the named
snapshots before and after. Keep only changes
that help the task at hand.

- [ ] **B1 Dashboard** — In `tabs`,
  strengthen progress text and bars, soften
  the dashed Add card and distinguish logged
  cards beyond color. Try “2 of 4 challenges
  done today.” Count active challenges only.
  Verify the starting test, a missed target,
  all done and zero active.
- [ ] **B2 Detail** — In `challengeDetail`,
  `detailToday` and `noHistory`, label the
  ring “Latest result” with units or
  “Starting point” when history is empty.
  Show tomorrow's target after logging. Try
  the chart above three recent entries with
  **See all**. Retain edit and delete access,
  teach gestures once and keep the primary
  action easy to reach.
- [ ] **B3 Logging** — In `logAttempt` and
  `logTimed`, name the challenge and selected
  day's target. Make direct typing
  discoverable. Compare a bottom Save above
  the keyboard with the toolbar. The target
  is already prefilled. Only add **Hit
  target** if it saves taps without causing
  accidental logs or bypassing A7.
- [ ] **B4 Enrollment** — In `enrollIntro`,
  `enrollTest`, `enrollGoal` and
  `customTimed`, try four progress segments
  with an accessible step count. Provide a
  visible exit throughout. Align custom and
  built-in labels and controls. Verify Back
  retains entries and Cancel creates no
  challenge or reminder.

### Copy to try in context

| Current English | Candidate |
| --- | --- |
| Get to 100 in one go. | Build up to 100 in one set. |
| Do 1 more each day | Build your strength |
| Say that's 5. | For example, 5 push-ups. |
| Be honest&#59; small steps add up. | Start wherever you are. |
| Track anything else, like squats. | Create your own challenge. |
| You can do 1 today. How many do you want to reach? | You’re starting at 1. What’s your goal? |
| Daily step | Daily increase |
| Try 11 today | Today’s target · 11 |
| Done: 20 | 20 completed |
| How many did you do? | How many push-ups did you do? |
| How many did you do? (timed) | How long did you hold it? (plank) |
| Good effort! | Every rep counts! (reps only) |
| You did 8, and every one counts. Next time, try for 9. | 8 logged. Aim for 9 next time. |
| Keep going | Start new goal |

Match actual string keys before editing. Use
a neutral prompt such as “How long did you
go?” for arbitrary timed activities. Check
singular and plural units, custom names, and
whether the revised onboarding still teaches
how the daily increase works.

## C. Calendar, form tips and celebrations

- [ ] **C1 Calendar** — Compare `calendar`,
  `calendarEmpty` and `calendarDay`. Add a
  marker legend and a monthly summary such as
  “4 days logged.” Count distinct days. Make
  logged dates visibly tappable, separate
  crowded large-text dates and give empty
  months a useful hint. Test multiple
  challenges on one day and month changes.
- [ ] **C2 Form tips** — Try an exercise
  illustration with a concise description.
  Keep instructions readable without the
  image and verify layout with large text and
  in both appearances.
- [ ] **C3 Results** — Compare `logResult`,
  `logMissed` and `goalReached`. Emphasize
  personal bests and improvement from the
  start. Consider 25%, 50% and 75% milestones
  and a special 100 celebration. Decide how
  to handle crossed milestones, edits and new
  goals before adding state. Avoid repeat
  rewards or stacked dialogs. Respect Reduce
  Motion and celebrate custom goals too.

## Verification for implementation PRs

- Extend ChallengeDraftTests, ChallengeTests,
  LoggingTests, PhoneNotifierTests and
  ReminderTests as relevant. Exercise
  persistence after relaunch and synced
  changes where the data model is affected.
- Cover changed flows in UI tests. Review
  light, dark, large text and Duo snapshots,
  localization and any affected App Store
  screenshots. Verify VoiceOver labels,
  keyboard dismissal, touch targets,
  animation and haptics on a device. Record
  anything still unverified.

[1]:
  PRODUCT.md
[2]:
  https://github.com/Gastly92/one-hundo/tree/cf0a670
[3]:
  ../OneHundoTests/__Snapshots__/SnapshotTests
[4]:
  PRODUCT.md
[5]:
  ../WORKFLOW.md
[6]:
  ../OneHundo/Views/Components/NumberEntry.swift
[7]:
  ../OneHundo/Support/NumberText.swift
[8]:
  ../OneHundo/Models/ChallengeDraft.swift
[9]:
  ../OneHundo/Models/ChallengeDraft.swift
[10]:
  ../OneHundo/Models/Challenge+Logic.swift
[11]:
  ../OneHundo/Views/Screens/ChallengeDetailView.swift
[12]:
  ../OneHundo/Views/Screens/LogAttemptView.swift
[13]:
  ../OneHundo/Support/Notifier.swift
[14]:
  ../OneHundoTests/__Snapshots__/SnapshotTests/testEveryScreen.logReplace-light.png
[15]:
  ../OneHundo/Views/Screens/AddChallengeView.swift
[16]:
  ../OneHundo/Models/Duplicates.swift
[17]:
  ../OneHundo/Support/SyncWatcher.swift
[18]:
  https://github.com/Gastly92/one-hundo/pull/153
[19]:
  https://github.com/Gastly92/one-hundo/pull/156
[20]:
  https://github.com/Gastly92/one-hundo/actions/runs/52136062736
[21]:
  https://github.com/Gastly92/one-hundo/actions/runs/52088069922
[22]:
  ../OneHundoTests/SaveTests.swift
[23]:
  ../OneHundoTests/RunTests.swift
[24]:
  https://github.com/Gastly92/one-hundo/pull/158
[25]:
  https://github.com/Gastly92/one-hundo/pull/159
[26]:
  ../OneHundoTests/CorrectionTests.swift
