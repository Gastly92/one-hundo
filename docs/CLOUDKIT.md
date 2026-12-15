# iCloud schema (CloudKit)

iCloud keeps app data in two environments.
TestFlight and App Store builds always use
**Production**, which only takes record
types and fields that were first made in
**Development** and then deployed. Without
that, sync quietly does nothing (the app
still works on the phone).

A Mac build normally makes them. TestFlight
can't: its signing always sets Production,
even when the app asks for Development
(tried in PR #101; Apple confirms it on
its forums). An ad hoc build ("Release
Testing") can use Development, so a
one-off ad hoc build installed on the
owner's iPhone makes them, using Apple's
own `initializeCloudKitSchema` (it sends a
sample of every field, so fields that are
always empty so far are made too).

Do this again whenever a schema version
adds a field (Production can only grow:
new fields, never renamed or removed).

## 1. Choose a signing check or install

By default the workflow checks signing
and deletes the build on the runner.
An ad hoc profile can include registered
device IDs. Never publish the IPA to a
public release or Actions artifact.

[Run #6](https://github.com/Gastly92/one-hundo/actions/runs/49464338894)
verified private R2 delivery. The app
installed on a registered iPhone and
reached **Check CloudKit Console**.
The 15-minute limit applies only to
installation. Once installed, the app
can run after the links expire.

## 2. Get the device ID
Skip this if the phone is registered.
Open [Find your UDID](https://ios-template-tools.yasinsonui.workers.dev/udid)
in Safari.
Follow the instructions to check the
unsigned profile and copy the ID.
Remove any remaining profile in Settings
→ General → VPN & Device Management.

## 3. Register the iPhone
1. Open
   [Devices](https://developer.apple.com/account/resources/devices/list).
2. Tap **+**, platform **iOS**, a name
   (e.g. "My iPhone"), and paste the ID.
3. **Continue** → **Register**.

Once, also register the schema app's ID:
1. Open
   developer.apple.com/account/resources/identifiers,
   tap **+** → **App IDs** → **App**.
2. Description `One Hundo Schema`, Bundle
   ID **Explicit**:
   `com.gastly92.onehundo.schema`.
3. Tick **iCloud** with **Include
   CloudKit support**, and under
   **Edit**/**Configure** tick the
   container `iCloud.com.gastly92.onehundo`.
4. Tick **Push Notifications**.
5. **Continue** → **Register**.

## 4. Prepare the private install

Run [Schema build](https://github.com/Gastly92/one-hundo/actions/workflows/schema-build.yml)
on a trusted branch. The template adds
the Swift helper and checks the exported
Development app. For a signing check
leave **Prepare private install** off.

For an install, check that the
[private R2 bucket](https://dash.cloudflare.com/?to=/:account/r2/overview)
has public access disabled and the
one-day deletion rule enabled. Follow
the [template guide](https://github.com/Gastly92/ios-template/blob/main/docs/SCHEMA.md)
for credentials and Worker setup.

1. Select **Prepare private install**.
   Run it once. Find the install file
   prefix in the successful run summary.
2. In Safari, open R2 and download the
   matching text file from
   `ios-template-schema-builds` to
   On My iPhone. Keep it private. Anyone
   with it can download the build until
   the links expire after 15 minutes.
3. In [the schema picker](https://ios-template-tools.yasinsonui.workers.dev/schema)
   select that file. Verify the bucket,
   tap **Install schema app** and check
   the prompt names One Hundo Schema.
   If expired, run a new build.
4. Delete the local file. The lifecycle
   rule cleans up R2 separately.

## 5. Run it once
1. iOS opens ad hoc apps only with
   **Developer Mode** on: Settings →
   Privacy & Security → Developer Mode
   (it shows once such an app is
   installed), then restart and confirm.
2. Open **One Hundo Schema** on Wi-Fi,
   signed in to iCloud, and keep it open
   until it says **Check CloudKit
   Console**. If an error appears,
   resolve it before deploying.

## 6. Check and deploy schema changes

For an installer test with no schema
changes, skip to cleanup. Only deploy
when adding new record types or fields.

1. In Safari open icloud.developer.apple.com
   → **CloudKit Database** (the desktop
   site, via **aA**, if it's cramped).
2. Pick `iCloud.com.gastly92.onehundo` and
   **Development**. Under **Schema** →
   **Record Types**, check for
   `CD_Challenge` and `CD_Attempt`, with
   fields such as `CD_copyID`,
   `CD_loggedAt` and `CD_completedDate`.
3. Tap **Deploy Schema Changes…**, look
   over the list, and **Deploy**.
4. Switch to **Production**: the same
   record types are there.

## 7. Clean up
Delete **One Hundo Schema** from the
phone, and turn Developer Mode off again
if you like (another restart). Keep the
regular One Hundo app installed.
