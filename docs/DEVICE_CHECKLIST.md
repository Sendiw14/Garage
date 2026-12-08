# Device checklist

Checks that need a physical iPhone, real people or an Apple account. None of these has been run.
Simulator and unit results do not count for haptics, frame pacing, battery, memory or launch time
(plan 6.8 and 16.1).

## How to record a result

For every row write: device model, iOS build, app commit, date, pass or fail, and the artifact
(screen recording, Instruments trace or note). Use a Release build for all measurements.
Do not commit device names, UDIDs or recordings that show personal data; the repository is public.

## 0. Setup (needs your decision)

- [ ] Choose an Apple team and signing. A free personal team can install on your own phone;
      TestFlight, CloudKit and push need the paid program.
- [ ] Reference devices (plan 15.3): an iPhone 11 class phone, a mid-range recent phone, the newest phone.
- [ ] One device on the iOS 26 floor, to check availability guards.
- [ ] Build and install: `xcodegen generate`, open `Garage.xcodeproj`, pick the team, run the Release configuration.
      The sample garage is seeded only in Debug builds, so add data first in Debug and keep the app installed.

## 1. Haptics (plan 6.3)

- [ ] Wheel detent: light, one per digit step.
- [ ] Fast flick: ticks are coalesced to at most 12 per second and do not buzz.
- [ ] Rollover: medium tap, felt even during a fast flick.
- [ ] Service stamp: one transient with a short soft tail, only after the record is saved.
- [ ] Marker relight: one soft tap per service, not one per marker.
- [ ] Vehicle switch: one selection tick at commit, none during the drag.
- [ ] Haptics off: every flow still completes and shows the same information.
- [ ] Low Power Mode and a silenced phone behave as expected.

## 2. Sound (plan 6.4)

- [ ] Sound is off after a fresh install.
- [ ] With sound on, music keeps playing underneath (ambient category).
- [ ] Silent switch and Focus mute the sounds.
- [ ] Tick, detent, relight, stamp and start sound right and sit below system alerts.

M01 has no Settings screen (PR19 is M09), so the sound switch has no UI yet. Test it with the
`garage.sound` default or wait for M09.

## 3. Motion (plan 6.8)

Record at 60 fps and compare with the timelines in plan 6.5.

- [ ] First draw of the Blueprint Line on GA01, hatchback and sedan.
- [ ] Hero numeral and gauge ratchet.
- [ ] Vehicle switch by swipe and by picker, including a reversal mid-way.
- [ ] Odometer Wheel drag, momentum and rollover.
- [ ] Service stamp sequence in CA08.
- [ ] Second gesture at about 25, 50 and 75 percent of each: end state correct, no stale value.
- [ ] Instruments Animation Hitches over each sequence; write the baseline and set the threshold.
- [ ] Reduce Motion on: each sequence has a static or fade equivalent.
- [ ] Decide: freeze the motion timings or revise them (Gate 1 exit).

## 4. Performance (plan 15.3, Release build)

| Metric | Target | Measured |
| --- | --- | --- |
| Cold launch to usable interface | p95 at most 1.5 s | |
| Warm launch | p95 at most 0.5 s | |
| Garage first frame from snapshot | under 100 ms | |
| Memory on GA01, CA08, CA11 | under 200 MB resident | |
| Derived read, 50,000-event ledger | p95 under 50 ms | |
| Rebuild of one vehicle | under 5 s | |
| Append at 10,000 events | no visible delay | |

The store spike has host and simulator numbers only (`docs/SPIKES_M00.md`).

## 5. Accessibility on device (plan 16.4)

To be run by someone other than the implementer where possible.

- [ ] VoiceOver: open GA01, hear vehicle, hero value and unit, switch vehicle, open the hero task.
- [ ] VoiceOver: add a reading with the wheel (adjustable, plus and minus 10 and 100 actions) and with typing.
- [ ] VoiceOver: add a service, hear the confirmation and the new next-due value.
- [ ] Voice Control and Switch Control over the same three journeys.
- [ ] Full Keyboard Access with a hardware keyboard, including arrow keys on the wheel.
- [ ] Largest accessibility text size, Bold Text, Increase Contrast, Reduce Transparency.
- [ ] Contrast of the toolbar buttons over glass, judged on a real display.
- [ ] At least two daily users of assistive technology before submission (open item 21.3).

## 6. Graphics (plan 7.4, 7.5)

- [ ] Open `Assets/models/sedan_blockout.usdz` in Reality Composer Pro.
- [ ] Render it on an iPhone 11 class device and record frame time and memory.

## 7. System limits

- [ ] Pending local notification limit on device (the simulator kept 64 of 100).
- [ ] More than 40 reminders across three vehicles: armed and queued lists match pending requests (E2E24, M04).
- [ ] Live Activity and widget behaviour against plan 8.5.
- [ ] On-device model availability and cost on each reference device (plan 8.3).
- [ ] Process kill during save on device (E2E29); the simulator run does not cover real power loss.

## 8. Studio-Lift photo set

- [ ] Provide 40 photos you own the rights to, covering the cases in `docs/SPIKES_M00.md`.
      Pass: at least 30 acceptable, with clean failure handling.

## 9. Two-device sync

- [ ] Two devices on the same iCloud account, paid developer program, CloudKit container.
      Until this passes the app stays local-only (see `docs/DECISIONS.md`).

## 10. People (Gate 1 and Gate 0 items)

- [ ] 8 to 12 owner interviews and six competitor teardowns (plan 2.6).
- [ ] Five owners try the Hero Slice (plan 16.7). Record findings and decide changes in writing.
- [ ] Approve or change `docs/DESIGN_TIERS.md`.
