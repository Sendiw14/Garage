# Screen states

Plan 14.2: every screen marks every state Required, Not applicable (with a reason) or Deferred (with the milestone). This covers the three screens built so far.

Images live in `Tests/AppTests/Snapshots/<iOS version>-<screen size>/`, one per state and variant, and are checked by `Tests/AppTests/ScreenStateSnapshots.swift`. A missing image is recorded and fails once. To re-record, delete the file, run, look at the new image, and run again. Images are valid only for the iOS version and screen size in the folder name; on any other, they are recorded fresh and prove nothing until looked at.

## GA01 Main garage

| State | Status | Evidence or reason |
| --- | --- | --- |
| Loading | Required, partly built | `ga01-loading`. Placeholder after 100 ms. It is one line of text, not a skeleton matching the layout, and the first frame does not come from a stored snapshot (plan 14.5). Deferred: M02 |
| Empty | Required, partly built | `ga01-empty`. Explains the value, offers no action: the action is onboarding (OB04). Deferred: M03 |
| Partial | Required | `ga01-partial-no-reading`, `ga01-partial-no-tasks`. No Add first task action yet. Deferred: M04 |
| Populated | Required | `ga01-populated`, `ga01-overdue`, `ga01-long-names` |
| Error | Required, partly built | `ga01-error`. The SH09 recovery surface is Deferred: M02 |
| Offline | Not applicable | Local data only until sync (M10) |
| Permission denied | Not applicable | Asks for no permission |
| Locked | Not applicable | Holds no vault content (plan 14.5) |
| Restoring | Required, partly built | The selected vehicle is restored. Tab and stack restoration come with the navigation shell. Deferred: M02 |
| Stale | Deferred: M09 | Applies to widget-sourced data |
| Conflict | Deferred: M10 | Needs sync |
| Destructive pending | Not applicable | No destructive action on this screen |
| Read-only | Deferred: M03 | Archived vehicles (GA11) do not exist yet |

## CA11 Update odometer

| State | Status | Evidence or reason |
| --- | --- | --- |
| Loading | Not applicable | One local read of one vehicle's history; no placeholder is drawn |
| Empty | Required | `ca11-empty` (no earlier reading) |
| Partial | Not applicable | The form has one value |
| Populated | Required | `ca11-populated`, `ca11-lower-reading` |
| Error | Required | `ca11-error` (write failed, entry kept, Retry), `ca11-unreadable` (read failed, Retry) |
| Offline | Not applicable | Local data only |
| Permission denied | Not applicable | Camera capture is CA23 (M04) |
| Locked | Not applicable | No vault content |
| Restoring | Deferred: M02 | An in-progress draft is **not** restored after the app is terminated (plan 9.2) |
| Stale | Not applicable | Reads the ledger when it opens |
| Conflict | Deferred: M10 | Needs sync |
| Destructive pending | Required | System dialog, so not imaged. UI test `testCancellingAChangedReadingAsksFirst` |
| Read-only | Deferred: M03 | Archived vehicles do not exist yet |

## CA08 Add service

| State | Status | Evidence or reason |
| --- | --- | --- |
| Loading | Not applicable | One local read of one vehicle's history; no placeholder is drawn |
| Empty | Required | `ca08-empty` (no tasks defined) |
| Partial | Not applicable | Unfilled fields are shown as unfilled in the populated image |
| Populated | Required | `ca08-populated`, `ca08-saved` |
| Error | Required | `ca08-problems` (invalid input), `ca08-error` (write failed), `ca08-unreadable` (read failed) |
| Offline | Not applicable | Local data only |
| Permission denied | Not applicable | Asks for no permission |
| Locked | Not applicable | No vault content |
| Restoring | Deferred: M02 | An in-progress draft is **not** restored after the app is terminated |
| Stale | Not applicable | Reads the ledger when it opens |
| Conflict | Deferred: M10 | Needs sync |
| Destructive pending | Required, not tested | Same discard dialog pattern as CA11; no automated check of this one |
| Read-only | Deferred: M03 | Archived vehicles do not exist yet |

## Cross-cutting variants

| Variant | Status |
| --- | --- |
| Light, dark, increased contrast | Imaged for every state above |
| Largest text tested (`accessibilityExtraLarge`) | Imaged for every state. The very largest size is checked only on GA01 by `testLargestTextKeepsTheDrawingAndTheName` and one screenshot |
| Smallest text size | Not tested |
| Reduce Motion | Images are rendered with it on; `testReduceMotionPathCompletesTheSameFlow` covers the flow |
| Reduce Transparency | Not tested |
| VoiceOver | Accessibility audit only; the spoken script needs a device (`DEVICE_CHECKLIST.md`) |
| Switch Control, Full Keyboard Access | Not tested |
| Long names and numbers | `ga01-long-names`. Not imaged for CA11 or CA08 |
| Right-to-left, doubled strings | `PseudoLocaleTests` (screenshots, not golden images) |

## Known visual limit

At large text, the CA11 write-error and read-error states truncate the title "Update odometer" beside the wider Retry button. The title is a system navigation title.
