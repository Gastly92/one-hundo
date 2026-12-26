# One Hundo UX review and implementation plan

**Status** — Proposed for review.
[PRODUCT.md][1] describes current behavior.
Merging this plan records the findings and
leaves implementation decisions open.

Reviewed [cf0a670][2] using Swift source and
[saved screens][3] in light, dark, large text
and Duo layouts. No live device run. The
examples below are checks to reproduce, not
observed device results.

## How to pick this up

1. Reviewers can cite the IDs below,
   challenge the evidence and mark proposals
   **accept**, **revise** or **defer** with a
   reason. Settle the history and unit rules
   in A2–A4 before changing stored data.
2. On the latest main, reproduce the selected
   items. Start with A1 and A5 if product
   decisions are still open. Work in the
   three suggested batches below, grouping
   related changes to conserve CI.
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

These risks follow from the code. Confirm
each with a failing test before choosing the
fix.

[First implementation PR][18] covers A1
and A5. A2–A4 still need product decisions.
A6 and A7 remain open.

### A1. Empty fields can submit stale data

[NumberEntry][6] updates its binding only
when [NumberText][7] returns a number. Clear
a prefilled 11, then try Save. The field can
look like zero while the binding still holds
11.

- [ ] Block submission while empty or
  invalid. Preserve explicit zero where
  allowed. Retest typing, pasting, stepping
  and goal presets across logging,
  enrollment, custom challenges, settings and
  new goals.

### A2. Changing units relabels history

[ChallengeDraft.apply][8] changes the unit
without converting values. Change a 45-second
plank to minutes and inspect history, best,
daily increase and goal.

- [ ] Decide whether to lock units after the
  first entry (recommended, including the
  starting test) or offer an explicit
  migration with a preview. Never silently
  turn 45 seconds into 45 minutes. Define
  rounding for partial minutes and keep reps
  separate from time. Test cancellation and
  reopening the challenge.

### A3. Completion changes in Settings

Finish at 100, then raise the goal to 150 in
Settings. [Applying settings][9] can set
completion but never clears it. Saving
unrelated settings while still above goal can
also stamp a new completion date.

- [ ] Match **Set a new goal** when raising
  the goal above the current result, subject
  to the A3/A4 rule below. Verify active
  placement, history and reminder
  eligibility. Preserve the original date on
  unrelated edits. Check lowering the goal
  against the celebration described in
  PRODUCT.md.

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

[AddChallengeView][15] allows one active run
per built-in. A fresh run has its own ID.
[Duplicates][16] groups by ID, then by day
within a run. [SyncWatcher][17] merges and
plans reminders without checking completion.

**Maintainer decision before implementation**
Choose how to represent an older run that
no longer qualifies while a newer run is
active. Proposal — keep the newer run active
and the corrected one inactive, with its
history visible and no false “Reached” claim.
Allow an explicit resume once the active
slot is free. Never silently merge or delete
either history to satisfy the limit.

- [ ] Finish Push-ups, start a fresh run,
  then raise the older goal or correct its
  only winning attempt. Test both goal
  entry points. Keep both IDs and histories,
  one active run and only that run eligible
  for reminders. Repeat with no active run
  to check normal reopening.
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

### A5. A failed save can still show success

[LogAttemptView.save][12] ignores save errors
before presenting the outcome. Search other
screens for `try? modelContext.save()` when
fixing this.

- [ ] Inject a failure. Keep the input
  available, show a retry action and suppress
  success feedback. Check that retry persists
  exactly one entry and cancellation leaves
  no unintended pending changes. Cover
  creation, edits, deletion and goal changes
  too.

### A6. Blocked reminders

[PhoneNotifier.ask][13] discards the
authorization result. Enable reminders, deny
access and reopen Settings.

- [ ] Explain when this device cannot deliver
  reminders and offer **Open Settings**.
  Refresh on return. Keep the synced
  preference separate from device permission.
  Test denied, granted and changed access
  with a fake notification hub and verify the
  prompt on device.

### A7. Replacing a past result

In [logReplace][14], a small note is the only
warning before replacing 20 with 16.

- [ ] Show date, old value and new value
  together. Change **Save** to **Replace**
  for a collision. Choose an unused date and
  verify the warning clears. Cancel must
  preserve 20. Replace must leave one entry.
  Keep ordinary edits and new logs quick.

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
