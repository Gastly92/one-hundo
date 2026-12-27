# One Hundo UX review and implementation plan

**Status** — Five of seven A items shipped
to TestFlight. A2 is in [PR #158][24],
not yet on a device. A4 needs a decision.
B and C are design proposals. See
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
   reason. Settle A4 before changing how
   corrections affect wins.
2. On the latest main, reproduce the selected
   items. Group related changes by section
   to conserve CI. B can proceed while A4
   is open.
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

[Recording][10] sets completion when the
count qualifies. [History deletion][11]
removes the attempt without revisiting
completion.

- [ ] Decide whether completion survives a
  correction. Proposed rule — if the only
  qualifying entry was a mistake, reopen the
  challenge subject to the rule below.
  Test editing 100 to 90 and
  deleting 100, with and without another
  qualifying entry. Include backdated
  attempts, a goal lowered in Settings and a
  later goal on the same challenge. Verify
  the date, card, ring, reminders and history
  agree after reload.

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
- [ ] Sync a correction from another device.
  Also merge competing same-day entries of
  100 and 90 in both arrival orders. Vary
  which was logged last. After merging days,
  reconcile completion against surviving
  evidence for that goal before scheduling
  reminders. Retain a valid completion date
  if supported by another win or a recorded
  goal reduction. Define how to preserve
  that evidence across sync. Verify both
  devices agree after repeated sync and
  relaunch, including the two-run case.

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
