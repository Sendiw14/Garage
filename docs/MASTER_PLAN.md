# GARAGE. Master Development Plan v2.0

Planning baseline Dec 9, 2026 · @sendiw · Status: plan only, no implementation started

## 0. Document control

This is the single consolidated plan for GARAGE. It supersedes the v1.1 Master Development Blueprint, keeps every approved v1.1 requirement as the minimum baseline, and folds in the 16 improvements from the v1.1 critical review. Status: plan only. No code, designs, 3D assets or test evidence exist yet.

| Item | Value |
| --- | --- |
| Product | GARAGE. (provisional name), native iOS vehicle ownership app. Tagline: More than a car. |
| Version | 2.0, planning baseline |
| Supersedes | v1.1 (08 Dec 2026) |
| Baseline rule | Nothing in v1.1 is removed, simplified or replaced by a placeholder. Where v2.0 changes a v1.1 decision, the change is a stronger version and is named as Upgrade. |
| Build rule | Nothing is built until the milestone gate before it passes (section 17). |

### Evidence labels used throughout

| Label | Meaning |
| --- | --- |
| Verified | Checked against a primary source on 09 Dec 2026; source in section 23 |
| Plan | A requirement or design decision of this plan |
| Assumption | My call, stated so you can reject it |
| Estimate | Judgment with no benchmark behind it |
| Unverified | Could not be checked; must be confirmed in the named milestone |

### Review recommendations adopted

You asked for the review recommendations to be consolidated, so all of them are adopted here. Each can be reversed individually.

| ID | Adopted as | Where |
| --- | --- | --- |
| C1 | Blueprint Line vehicle renderer, the universal Tier 1 hero | 5.1 |
| C2 | Studio-Lift for owner photos, Tier 0 upgrade | 5.2 |
| C3 | Odometer Wheel signature input | 5.3 |
| C4 | Named motion language with spring parameters | 6 |
| C5 | Expanded-width hero numeral, kilometers to next service | 4.3 |
| C6 | Liquid Glass stance | 4.5 |
| C7 | Contrast-corrected color tokens, full dark set | 4.2 |
| C8 | Data-entry friction reducers | 8.2 |
| C9 | Labeled Demo Garage | 5.10 |
| C10 | Service Passport promoted to launch, hash-chained history | 5.9 |
| C11 | On-device intelligence, optional, always with fallback | 8.3 |
| T1 | Immutable event ledger as a domain principle | 11.4 |
| T2 | Persistence and sync spike widened to CKSyncEngine | 11.5 |
| T3 | Route samples stored as files, summaries in the database | 11.4 |
| T4 | Notification scheduling window and Live Activity limits | 10.8 |
| T5 | Vault recovery key specified | 10.6 |
| P1 | Hero Slice milestone before full design | 17 |
| P2 | Tiered design: bespoke hero screens plus system-composed screens | 17 |
| P3 | Effort re-baselined after the slice | 17.3 |
| P4 | Numeric self-scores replaced by a known/unknown table | 22 |
| P5 | Competitor teardown and portfolio assets deliverable | 17 |

### Assumptions made in this plan

1. Solo developer, first-year student, native SwiftUI only. No web demo, no cross-platform layer. (Assumption, consistent with your earlier choices.)
2. The Poster direction you chose earlier stays the visual base: light, type-led, one dominant number, one bold flat car. The dominant number is kilometers to next service, because a health score is rejected on honesty grounds (section 3.4).
3. GARAGE ships first as a GitHub showpiece and TestFlight build. The Pro subscription is fully specified and built in M09, and nothing in M03 to M08 depends on it. App Store release stays in scope.
4. Deployment target iOS 26.0, primary iOS 27. English first; Sinhala and Tamil after professional review.
5. No Apple Intelligence dependency anywhere. Intelligence features are enhancements with full manual fallbacks.
6. Blender availability on your computer is not assumed. Section 7.4 records what could be verified.

## 1. Executive summary

GARAGE. is a native iOS home for everything about owning a vehicle, designed to feel like a personal motor gallery rather than a dashboard, and this plan is ready to start discovery and a device-tested Hero Slice but not the full build.

### Product thesis

Owners keep vehicles for years, and the useful record of that time is scattered across receipts, glove-box paper, notes and memory. GARAGE. is the one place that holds it: maintenance that is calculated honestly, costs that reconcile, documents that stay private, journeys that become memories, and a service history that raises resale trust. The core works offline with no account.

### Creative thesis: The Instrument Gallery

Every vehicle is drawn as a precision schematic in a porcelain-white studio. State is shown by the drawing itself: components re-light when serviced, the line redraws when you switch cars, and the one dominant numeral on the home screen is kilometers to the next service. Motion borrows from mechanisms (detent, ratchet, gauge sweep, shutter). The identity passes the swap test: replace the wordmark with another product's and the odometer wheel, line-drawn vehicle and numeral still belong only to a car app.

### What this plan adds to v1.1

- A license-free vehicle hero for every car, built from the line-drawing already on the v1.1 cover (5.1).
- Owner photos lifted into a virtual studio on device, so the majority tier looks premium without 3D rights (5.2).
- A tactile Odometer Wheel as the signature input, with a defined accessible equivalent (5.3).
- A named motion language with spring parameters, haptic and sound motifs (6).
- An append-only event ledger so sync conflicts are resolved by construction, with a CKSyncEngine decision gate (11.4, 11.5).
- A Hero Slice milestone that proves feel on a real device before the 149-screen design effort (17).
- Corrected color tokens: v1.1's orange-on-porcelain and white-on-orange pairs failed WCAG AA (4.2).

### Verified facts that shape the plan

| Fact | Source |
| --- | --- |
| Xcode 27.1 (build 27A9275) shipped 15 Oct 2026 with Swift 6.4 and requires macOS Tahoe 26.6 or later | [Apple release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-27_1-release-notes.md) |
| iOS 27 supports iPhone 11 and later, the same list as iOS 26 | [MacRumors](https://www.macrumors.com/2026/09/09/which-iphones-support-every-ios-27-feature/) |
| Apple Design Awards have six categories; the 2026 Visuals and Graphics and Interaction winners were praised for Liquid Glass integration and custom chart animation | [Apple Newsroom](https://www.apple.com/uk/newsroom/2026/06/apple-reveals-winners-of-the-2026-apple-design-awards/) |
| Unverified: SwiftData is reported not to let the app customize CloudKit conflict resolution (forum snippet only, thread not opened in full) | [Apple Developer Forums](https://developer.apple.com/forums/thread/751480) |
| CKSyncEngine exists from iOS 17 and leaves serverRecordChanged conflicts to the app | [Apple documentation](https://developer.apple.com/documentation/cloudkit/cksyncengine-5sie5.md) |
| Blender and Xcode are both installed on your Mac; versions not yet checked | Device probe, 09 Dec 2026 |

### Headline risks

1. Scope against one developer: the estimate is now 47 to 82 person-weeks (Estimate, section 17.3).
2. Nothing is designed yet, so motion and feel are unproven until the Hero Slice.
3. Sync conflict handling may not be buildable on SwiftData's automatic CloudKit sync (reported, unverified); the ledger design and the M00 spike decide this.
4. Exact-model 3D has rights and effort risk; Blueprint Line and Studio-Lift remove the dependency from launch.
5. Low willingness to pay is unvalidated, so the subscription is built last.

Apple Design Award quality is an aspiration this plan aims at, not a claim. The assessment in section 22 lists what is verified and what is not.

## 2. Product strategy and scope

GARAGE. targets owners who want a trustworthy vehicle record that is also a pleasure to open. Launch is a complete offline ownership core plus the signature experiences; anything that depends on a third party stays gated until it is verified.

### 2.1 Audiences and jobs

| Audience | Job to be done | Launch value | Evidence still needed |
| --- | --- | --- | --- |
| Everyday owners | Never miss a service or a document renewal; know what the year cost | Reminders, logs, vault, yearly insights | Interviews on current workaround |
| Enthusiasts | Show the car and document modifications | Living Garage, Studio, saved builds, identity card | Willingness to pay for visual depth |
| New owners | Know what to track and when | Honest setup with unknowns, document vault | Where first-time owners get stuck |
| Multiple-vehicle owners | One place for several vehicles, comparison | Collection, comparison, per-vehicle isolation | Typical vehicle count |
| Road-trip owners | Keep journeys as memories | Drive journal, replay, recap | Frequency of recording |
| Sellers and buyers | Prove history to a buyer | Service Passport | Whether buyers trust owner-held records |
| Collectors | Preserve provenance | History, identity card, photo archive | Segment size |

Sri Lanka and Japanese-import ownership shape the data model: identifiers are not always standard VINs, currency is often LKR, and revenue licenses and emission certificates are common document types. (Assumption, from your market; confirm in interviews.)

### 2.2 Competitive evidence

No competitor analysis existed in v1.1. These prices are US figures relayed by one secondary article and are not checked against store listings. Source: [Editorialge comparison](https://editorialge.com/car-maintenance-tracker-apps/).

| App | Positioning | Paid tier |
| --- | --- | --- |
| CARFAX Car Care | Hands-off reminders and recalls; fills in service history itself | Free |
| Drivvo | Full cost tracking | Free for 2 vehicles, then paid plans |
| Fuelio | Logging without an account | Pro $17.99 per year |
| My Car | Cheap cross-device logbook | $10.99 per year after 3 free vehicles |
| Simply Auto | Mileage for tax and reimbursement | Gold $9.99 one time |
| Fuelly | Real-world fuel economy | $7.99 per year |
| AUTOsist | Fleets and small businesses | Plans from $9.99 |

Three findings change the plan:

1. The v1.1 Pro hypothesis of $39.99 per year is about 2 to 5 times the paid tiers above ($39.99 divided by $17.99 and by $7.99). Price must be tested, not assumed (2.5).
2. The article credits CARFAX's retention to typing less, and lists reminder fatigue, exports locked behind paywalls and mileage reminders that drift when the odometer is not updated as common complaints. GARAGE. answers these with friction reducers (8.2), bounded reminders (10.8), free export, and odometer estimates (10.2).
3. The article describes no design-led product. That is my reading of one source, not a market study. The interviews and teardown in M00 must confirm whether visual identity is a purchase driver or only a differentiator.

### 2.3 Pillars

| Pillar | Product outcome |
| --- | --- |
| Ownership | A complete digital home for every vehicle |
| Care | Documented maintenance, records, reminders and useful history |
| Experience | Journeys, maps, memories and automotive adventures |
| Intelligence | Understanding of expenses, energy efficiency and ownership patterns |
| Expression | Customization, digital identity and personal collections |
| Connection | Conditional workshops, suppliers and community |

### 2.4 Release scope

Launch is M00 to M11. Extended modules are M12 and carry their own gates. A conditional module that fails its gate stays unshipped and the release scope is revised in writing. No dead buttons, fictional diagnostics, invented fitment or simulated live data appear anywhere in a release build.

| Module | Launch deliverable | Extended or conditional |
| --- | --- | --- |
| Digital garage and vehicles | Photo-first profiles, Blueprint Line hero for every vehicle, Studio-Lift for owner photos, collection, history, demo garage | Larger licensed model library, advanced identification |
| Maintenance and service | Manual and documented schedules, completion records, earliest-due engine | Licensed schedules, verified workshop records |
| Expenses, fuel, charging | Complete logs, analytics, reports, odometer estimates | Automatic integrations |
| Documents and reminders | Local protected vault, scanning, deadlines, recovery key | Encrypted cross-device vault after validation |
| Drive journal and parking | GPS and manual entries, replay, privacy exports | Route discovery |
| 3D showroom and studio | Limited supported models, honest fallback, manual modifications | Wider asset library, advanced variants |
| Widgets, Live Activities, App Intents | Supported core workflows | More configurations |
| Apple Watch | Not a launch commitment | Glanceable reminders and logging |
| Diagnostics | Manual maintenance only | Read-only OBD-II tested adapter program |
| Parts intelligence | Manual part records, suppliers, notes | Verified catalog fitment and quotations |
| Community | Private shareable cards | Moderated public profiles, clubs, events |
| CarPlay | Not assumed eligible | Conditional on entitlement and Apple approval |
| Workshops | Manual records | Real partner availability and booking |
| Ownership transfer | Export, Service Passport, selective sharing | Verified recipient transfer process |
| On-device intelligence | Optional natural-language logging where hardware allows | Broader assistant features |

### 2.5 Monetization

The free tier keeps the emotional hook, because that is what makes people open the app daily. Pro gates depth and output, never access to a person's own records.

| Essential (free) | Pro |
| --- | --- |
| One active vehicle with Blueprint Line hero and Studio-Lift | Multiple active vehicles |
| Maintenance, service, fuel and expense logs; basic documents; essential reminders | Advanced analytics, comparison and reports |
| Vault, drive journal, parking | Exact-model 3D studio and premium environments |
| Export, deletion, historical access, Service Passport | Premium cards, themes and cinematic recap exports |
| Full history retained after any downgrade | Passport without GARAGE. branding (Assumption) |

- Price is a hypothesis. The v1.1 figure of $4.99 per month and $39.99 per year stays as the upper test cell. Assumption: test three annual price points at or below it, chosen after interviews, using StoreKit localized product data and TestFlight.
- Revenue sample, unchanged from v1.1 and not a forecast: 100,000 active users, 5% paid, $4.99 per month gives $24,950 per month gross before fees, tax, refunds, costs and churn. At $19.99 per year the same 5,000 payers give $99,950 per year, about $8,329 per month.
- Downgrade may restrict adding active vehicles and premium customization. It never restricts viewing, exporting, archiving or deleting historical records.
- StoreKit 2 behavior is specified in 10.9 and built in M09.

### 2.6 Success metrics and validation

Optimize task success and usefulness, never screen time. No growth targets are set before a beta baseline exists.

| Metric | Definition | Target |
| --- | --- | --- |
| Activation | First vehicle and first useful record in the first session | Set after beta |
| First care | First maintenance task or service logged by day 7 | Set after beta |
| Repeat records | Records per active vehicle per month | Set after beta |
| Reminder completion | Reminders followed by a logged service | Set after beta |
| Segment retention | Retention by audience segment | Set after beta |
| Conversion | Free to Pro, by price cell | Set after pricing test |
| Satisfaction | In-app opt-in prompt after a completed service | Set after beta |

Telemetry is opt-in and minimized, or aggregated App Store analytics only. No sensitive identifiers, documents or coordinates are ever collected.

M00 validation gates: 8 to 12 owner interviews including Sri Lankan and Japanese-import owners; a teardown of at least six competitor apps against the table above; a five-owner prototype test after the Hero Slice; a price test before any StoreKit build.

## 3. Creative direction

The chosen direction is the Instrument Gallery: a porcelain studio where each vehicle is a precision drawing, one numeral dominates each screen, and motion behaves like a mechanism. It was chosen over two contrasting concepts on originality, usability, brand fit and feasibility.

### 3.1 Three concepts compared

|  | A. Instrument Gallery | B. Night Garage | C. Field Notebook |
| --- | --- | --- | --- |
| Idea | Porcelain studio, line-drawn vehicles, poster-scale numerals, mechanical motion | Dark cinematic showroom, reflective paint, glowing instruments | Warm paper logbook, hand annotations, stamped service records |
| Originality | High: the line drawing and odometer wheel are specific to cars | Low: dark neon car imagery is the category default | High, but borrowed from journaling apps |
| Usability | High: light surfaces, large numerals, strong contrast | Medium: dark photography fights contrast and outdoor legibility | Medium: texture and handwriting hurt dense data screens |
| Brand fit | High: precise, premium, confident | Medium: loud, hard to keep honest about unknowns | Medium: warm but not premium-precise |
| Feasibility | High: Canvas, Metal and SwiftUI, no licensed meshes required | Low: needs exact 3D and heavy rendering on every vehicle | Medium: custom illustration volume |
| Battery cost | Low | High | Low |
| Verdict | Chosen | Rejected | Borrowed: the service stamp moment (5.7) |

The Poster direction you chose earlier is concept A in its purest form: light, type-led, one dominant number, one flat bold car. Dark appearance remains fully supported, and cinematic dark environments are reserved for the showroom and recap, as in v1.1.

### 3.2 Three governing principles

1. **The drawing is the interface.** Vehicle state appears on the vehicle: a serviced component re-lights, an overdue one carries a labeled marker, an unknown one stays outlined.
2. **One number, one car, per screen.** Each screen has a single dominant element. On Garage it is kilometers to next service; on Insights, the period total; on Drives, distance. Everything else is subordinate.
3. **Mechanical honesty.** Nothing animates unless something real changed. Motion mirrors a mechanism, and a gauge only sweeps to a value that was calculated.

### 3.3 Brand identity

| Element | Direction |
| --- | --- |
| Name and tagline | GARAGE. (provisional, trademark and App Store availability to be verified in M00); More than a car. |
| Wordmark | GARAGE with an orange period. The period doubles as the orange tenths window of a mechanical odometer, which links the wordmark to the signature input (Assumption). |
| Logo marks | Two candidates: three garage-door slats under a roof line; a geometric G monogram with orange accent. Chosen by optical testing at every icon size and in light, dark and tinted appearances. Manufacturer insignia are never copied. |
| App icon | Layered icon built for the system icon pipeline; layering and appearance support to be confirmed against current Apple tooling in M01 (Unverified) |
| Photography | Controlled studio light, architectural backgrounds, technical macro detail; owner photographs always central |
| Illustration | Custom schematic automotive components in the Blueprint Line style, labeled when generic |
| Typography | SF Pro for interface, SF Pro Expanded for hero numerals, SF Mono for instrument readouts; a licensed display face only if a measured need exists (4.3) |
| Sound identity | Five short mechanical sounds: tick, detent, relight, stamp, start. All opt-in, all optional (6.4). |
| Voice | Precise, concise, calm. Never playful about safety, never claims a diagnosis. |

### 3.4 Honesty as a design constraint

The earlier Poster concept used a large health number. It is rejected because GARAGE. cannot measure vehicle health, and a fabricated score is the highest-severity trust risk in the risk register. The replacement keeps the poster composition and changes the number to something true:

- Hero numeral on Garage: kilometers (or miles) to the next due item, from the earliest-due rule in 10.2.
- When nothing is configured, the numeral slot shows the odometer and a single action to add the first task. It never shows a placeholder score.
- Status colors always carry a text label and an icon. Unknown is never drawn red.

### 3.5 Originality audit

Swap test: replace the wordmark and copy with another product's. The Blueprint Line vehicle, odometer wheel and kilometers-to-service numeral cannot belong to another product category, so the identity passes. Generic patterns this plan deliberately avoids: stacks of rounded cards, decorative gradients, glassmorphism on content, meaningless statistics, stock car renders, and repeated identical animations.

The Apple Design Awards have six categories ([Apple Newsroom](https://www.apple.com/uk/newsroom/2026/06/apple-reveals-winners-of-the-2026-apple-design-awards/)). This table maps GARAGE. against them honestly. It is a design target, not a prediction.

| Category | Where GARAGE. competes | Gap to close |
| --- | --- | --- |
| Visuals and Graphics | Blueprint Line, Studio-Lift, animated charts, cohesive porcelain theme | Needs finished comps and device-tested animation |
| Interaction | Odometer Wheel, vehicle switch, interruptible gestures, Liquid Glass integration | Needs the Hero Slice to prove feel |
| Delight and Fun | Service stamp, first reveal, Year in the Garage | Needs authored haptics and sound |
| Inclusivity | Full VoiceOver and Dynamic Type parity, haptic alternatives, planned Sinhala and Tamil | Localization is post-launch |
| Innovation | On-device subject lifting and optional on-device intelligence | Must stay useful, not a novelty |
| Social Impact | Not a natural fit | Do not force it |

## 4. Design system

The design system is a three-layer token set (primitive, semantic, component) shipped as asset-catalog colors with light, dark and increased-contrast variants. Every color pair below was computed against WCAG 2.x contrast on 09 Dec 2026; v1.1's orange pairs failed and are corrected here.

### 4.1 Token architecture

| Layer | Example | Rule |
| --- | --- | --- |
| Primitive | porcelain, carbon, signalOrange | Raw values, never used directly in views |
| Semantic | background, surface, ink, inkSecondary, accentFill, accentText, statusCritical | What views use; each has light, dark and increased-contrast values |
| Component | odometerWheel.digit, statusChip.overdue | Bound to semantic tokens; documented with variants |

Tokens live in GarageDesign (11.6). A contrast test in CI fails the build if any documented text pair drops below its threshold.

### 4.2 Color and verified contrast

| Token | Hex | Use | Contrast |
| --- | --- | --- | --- |
| Porcelain | #F7F7F3 | Light background | Base |
| White | #FFFFFF | Light surface | Base |
| Carbon | #121416 | Primary ink | 17.19 on Porcelain |
| Titanium Text | #6B7075 | Secondary text | 4.66 on Porcelain, 5.00 on White |
| Titanium Line | #777D83 | Hairlines and icons, never text | 3.88 on Porcelain (non-text 3:1) |
| Signal Orange | #F45124 | Fills and brand accent; labels on it are Carbon | 5.32 with a Carbon label |
| Orange Text | #C8421D | Orange text and links on light | 4.60 on Porcelain, 4.94 on White |
| Racing Green | #197C55 | Success, with label | 4.82 on Porcelain |
| Amber Text | #A36210 | Approaching deadline, with label | 4.53 on Porcelain |
| Critical Red | #BD3039 | Error or overdue, with label | 5.36 on Porcelain |
| Midnight | #191C20 | Dark background | Base |
| Raised | #23272C | Dark surface | Base |
| Ink Dark | #F2F3F1 | Dark primary text | 15.36 on Midnight, 13.49 on Raised |
| Secondary Dark | #9AA1A8 | Dark secondary text | 6.54 on Midnight, 5.75 on Raised |
| Orange Dark | #F45124 | Accent on dark | 4.92 on Midnight |
| Green Dark | #429373 | Success on dark | 4.60 on Midnight |
| Amber Dark | #BA7520 | Deadline on dark | 4.60 on Midnight |
| Red Dark | #CE656C | Error on dark | 4.64 on Midnight |

Failures found in v1.1 (computed): white text on Signal Orange 3.47, Signal Orange text on Porcelain 3.23, Titanium on Porcelain 3.88, Amber on Porcelain 3.77, and on Midnight: Critical Red 2.97, Racing Green 3.30. Rules that follow: no white labels on orange; orange text uses Orange Text; dark status colors use their dark variants.

Open test: status-color pairs on the Raised surface, and every text-on-photo case, are re-tested in M01 with real compositions. Contrast over hero photography is a separate measured test (4.5).

### 4.3 Typography

| Role | Face | Behavior |
| --- | --- | --- |
| Interface text | SF Pro, system text styles | Scales with Dynamic Type through accessibility sizes |
| Hero numeral | SF Pro Expanded width, semibold | Scales with Dynamic Type; at accessibility sizes the layout stacks and the numeral takes its own line |
| Instrument readouts | SF Mono or tabular numerals | Fixed digit width so values do not jitter during transitions |
| Display or editorial | Licensed face only if a measured need exists | Rights recorded in the asset register |

Width variants are applied through the system font API; the exact SwiftUI modifier and its availability on iOS 26 are confirmed in the Hero Slice (Unverified). Sinhala and Tamil fall back to system fonts; their pairing with SF Pro is reviewed professionally before those languages ship (15.2).

### 4.4 Layout, shape and iconography

| Token | Specification |
| --- | --- |
| Spacing | 4, 8, 12, 16, 20, 24, 32, 40, 48, 64 pt; adaptive 20 pt screen inset |
| Touch targets | 44 by 44 pt minimum for ordinary controls |
| Radius | 8 to 12 small, 16 to 20 standard, 24 to 32 immersive |
| Borders and shadows | Neutral hairlines; shadow only for meaningful elevation |
| Iconography | SF Symbols plus an original automotive glyph set (components, body types, fuel types) with named accessibility labels |
| Layout | Content-first adaptive iPhone layouts, safe areas, keyboard avoidance, landscape only where supported, Dynamic Type |
| Foldable readiness | Layouts use size-adaptive containers and are checked in the iPhone Duo simulator that ships in Xcode 27.1; hardware availability is not verified |

The Duo simulator is confirmed in the [Xcode 27.1 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-27_1-release-notes.md), including limits (StandBy and most app extensions unavailable in that runtime). A foldable layout is a readiness check, not a launch feature.

### 4.5 Liquid Glass stance

Apple's 2026 Interaction and Visuals and Graphics winners were both praised for Liquid Glass integration ([Apple Newsroom](https://www.apple.com/uk/newsroom/2026/06/apple-reveals-winners-of-the-2026-apple-design-awards/)), so integration quality is a judged dimension. v1.1 said "avoid decorative glass" and never addressed the system material. The rules:

1. System chrome (tab bar, navigation bar, toolbars, sheets, menus, alerts) adopts the system material untouched. GARAGE. does not fight it.
2. Content surfaces are flat Porcelain, White, Midnight or Raised. No glass on content.
3. Custom glass appears only on floating controls over hero imagery (quick-add, replay transport), using system glass APIs, never a hand-made blur.
4. Every text and icon on glass passes contrast over the worst-case hero photo, at default transparency, with Reduce Transparency and with Increase Contrast.
5. Press coverage reports that iOS 27 adds a user-adjustable Liquid Glass transparency control ([Gizmodo](https://gizmodo.com/apple-announces-ios-27-for-iphone-with-new-liquid-glass-slider-2000768712)). I have not opened Apple's documentation for it (Unverified), so layouts must not depend on a specific glass opacity: legibility is tested at the most transparent setting.

### 4.6 Appearance

Light, dark and system are all supported with semantic variants. Light is primary. Dark Midnight surfaces are used for the showroom, replay and recap environments and whenever the system appearance is dark. Photography is never recolored; only its surrounding surface changes. Increased-contrast variants strengthen hairlines and darken Titanium Text.

### 4.7 Component inventory

| Component | Variants | States |
| --- | --- | --- |
| Odometer Wheel | Input, display, rollover | Idle, dragging, detent, disabled, VoiceOver adjustable, reduced-motion |
| Gauge | Distance remaining, period completeness | Unknown, scheduled, due soon, due, overdue, stale |
| Status chip | Label with icon and color | Each maintenance state plus deferred and not applicable |
| Hero numeral | Distance, total, duration | Value, unknown, loading, stale, accessibility-size stacked |
| Vehicle hero | Blueprint Line, Studio-Lift, 3D, photo | Loading, ready, fallback, switching, unavailable |
| Record row | Service, expense, fuel, charge, document | Default, linked, edited, conflict, locked |
| Timeline | Vertical history, route timeline | Empty, partial, gap, selected |
| Chart frame | Bars, lines, breakdown | Data, empty, incomplete period, accessible summary |
| Form field | Number, currency, date, picker, odometer | Valid, invalid with text error, disabled, focused, restored |
| Sheet and confirmation | Contextual sheet, destructive confirmation | Presented, dismissing, interrupted, destructive-named |
| Permission card | Camera, location, notifications, Bluetooth | Explain, granted, denied with alternative |
| Empty state | Per screen | Explains value, offers one real action |
| Toast and banner | Offline, sync, success | Appears only after the real event; never claims delivery without evidence |

## 5. Signature experiences

Ten experiences carry the identity. Each has a purpose, a behavior contract, a fallback and an acceptance test. Motion names (Detent, Settle, Ratchet and so on) are defined in section 6; timings here are design targets and are confirmed on device in the Hero Slice (17.2). Nothing in this section is Verified until it has run on hardware.

### 5.1 Blueprint Line vehicle hero

| Aspect | Specification |
| --- | --- |
| Purpose | Give every vehicle a distinctive, license-free hero from the first minute, with no photo and no 3D asset required (Tier 1) |
| Construction | Parametric side profile built from body type, wheelbase, overhang, roofline and stance parameters, drawn as stroked paths in SwiftUI Canvas, with Metal only if profiling shows a need |
| Honesty | Generic by design: the drawing says "a sedan", never "this exact model". The label reads Body type, not Model, until an exact asset exists |
| State on the drawing | Components (tires, brakes, battery, fluids) are small labeled markers; serviced items relight in Signal Orange for 1.2 s then settle to Carbon; overdue items carry a labeled marker; unknown items stay outlined |
| Draw-on | First appearance strokes the outline over 900 ms (Settle spring on the trim, linear on the stroke); later appearances cross-fade in 200 ms |
| Reduce Motion | No stroke drawing; static drawing with a 150 ms opacity change |
| Accessibility | One VoiceOver element: "Body type sedan. Next item: oil change in 1,200 km." Component markers are reachable by rotor |
| Performance | Redraw only on change; no continuous animation at rest; frame budget in 15.3 |
| Acceptance | Renders for every supported body type at all Dynamic Type sizes and both appearances; 10 reviewers shown 12 drawings pick the correct body type at least 9 of 12 (Estimate; adjust after the first panel) |

### 5.2 Studio-Lift

| Aspect | Specification |
| --- | --- |
| Purpose | Turn an owner photo into a studio hero, using the owner's own car (Tier 0 upgrade) |
| Pipeline | Vision foreground subject lifting on device, mask edge refinement, placement on a porcelain studio plane with a computed contact shadow and floor reflection fade |
| Fallbacks | If lifting fails or the mask is poor, show the original photo in a framed crop with a quiet note; the owner may retry or pick another photo. Never display a cut-out with visible artifacts as final |
| Privacy | Processing is on device; the original is stored in the app container; license plates can be masked by the owner before any sharing (5.10, 8.4) |
| Interaction | Drag to reposition the car on the plane; pinch to scale within limits; commit with a Settle; undo is always available |
| Reduce Motion | The lift is shown as a 150 ms cross-fade instead of the shutter reveal |
| Accessibility | Alt text prompts for a description ("Red hatchback, front three-quarter") with a generated suggestion the owner confirms |
| Acceptance | On a test set of 40 owner photos (varied light, angles, backgrounds), the share judged acceptable by a reviewer is recorded; the ship threshold is set after the first run, and failures always reach the fallback |

### 5.3 Odometer Wheel

| Aspect | Specification |
| --- | --- |
| Purpose | The signature input for distance, because odometer entry happens at every service and fuel stop |
| Behavior | Vertical digit wheels with detents; each digit rolls independently, rollover carries to the next wheel (999 to 000 advances the left wheel); tenths window is orange (3.3) |
| Haptics | One light tick per digit detent, one firmer tick on rollover; tick rate is capped so fast flicks do not saturate the engine (6.3) |
| Sound | Optional Tick, off by default (6.4) |
| Accessible alternative | A numeric text field is always one tap away and is the default when VoiceOver, Switch Control or Full Keyboard Access is on; the wheel also exposes the adjustable trait (increment and decrement by 1, 10, 100 through custom actions) |
| Validation | Value must not be below the last known reading unless the owner confirms a correction or odometer replacement (10.2); a plausibility check warns about unusually large jumps, never blocks |
| Units | Kilometers or miles from the vehicle's setting; conversion is shown, never silently applied |
| Reduce Motion | Wheel still scrolls with the finger; momentum is shortened and the rollover carry animation is replaced by an instant update |
| Acceptance | A new owner enters a seven-digit reading in under 8 s median in a five-person test (Estimate), and the numeric field path passes the full VoiceOver script (16.4) |

### 5.4 Hero numeral and gauge

| Aspect | Specification |
| --- | --- |
| Purpose | Make the Garage screen readable at a glance with one true number |
| Content | Distance (or time) to the earliest-due item per 10.2, in SF Pro Expanded semibold, with the item name beneath |
| Gauge | A thin arc under the numeral sweeps to the remaining fraction, only to a calculated value; no sweep when nothing changed |
| Unknown | The numeral slot shows the odometer and the action Add first task; the gauge is absent |
| Update | On value change the digits roll vertically (Ratchet, 320 ms) with tabular figures so width does not jitter |
| Accessibility | "1,200 kilometers to oil change." The gauge is decorative and hidden from VoiceOver |
| Large type | At accessibility sizes the numeral takes its own line and the gauge becomes a linear bar |
| Acceptance | No text truncation from the smallest to the largest Dynamic Type size on iPhone 11 and the largest supported iPhone; the numeral never shows a value that does not match the data (verified by unit test on the earliest-due rule) |

### 5.5 Vehicle switch

| Aspect | Specification |
| --- | --- |
| Purpose | Move between vehicles without leaving the context of the screen |
| Gesture | Horizontal swipe on the hero, or tap on the vehicle name for a collection sheet |
| Transition | The outgoing drawing de-lights its markers and slides 24 pt while fading; the incoming draws on in 450 ms; the numeral rolls (5.4). All of it is interruptible: a second swipe retargets from the current state |
| Isolation | Every record, reminder and total is scoped to the active vehicle; there is no cross-vehicle leakage in any view |
| Reduce Motion | Cross-fade of the whole hero in 150 ms |
| Acceptance | Rapid back-and-forth switching for 30 s produces no stale numeral, no mismatched drawing and no dropped interaction (automated UI test plus manual check) |

### 5.6 First reveal

| Aspect | Specification |
| --- | --- |
| Purpose | Make the first vehicle feel like it arrived |
| Flow | After the owner picks body type and enters name and odometer, the Blueprint Line draws on; the first marker lights as the owner adds the first task; a single haptic Settle lands the end |
| Duration | Target 2.4 s total; skippable by tap at any moment, which jumps to the end state |
| Honesty | No data is invented: the screen shows exactly what the owner entered |
| Reduce Motion | Static end state with a 150 ms fade |
| Acceptance | From first launch to a saved vehicle with one task is under 90 s median for a new owner (Estimate, measured in the five-person test), with no screen requiring more than one decision |

### 5.7 Service stamp

| Aspect | Specification |
| --- | --- |
| Purpose | Give completing a service a small, tactile reward that also confirms the record was saved |
| Behavior | On Save, a stamp mark (date and odometer) presses onto the record with a Detent haptic; the matching marker on the drawing relights; the numeral recalculates and rolls |
| Honesty | The stamp appears only after the write is durable in the local store; if the write fails, an error with Retry replaces it and no stamp shows |
| Sound | Optional Stamp sound (6.4) |
| Reduce Motion | Stamp appears with a 150 ms fade and the same haptic |
| Acceptance | Stamp and the state it implies never disagree: a UI test kills the app mid-save and verifies there is either a complete record and a stamp, or neither |

### 5.8 Drive replay

| Aspect | Specification |
| --- | --- |
| Purpose | Let owners relive a journey as a clean line on a map |
| Data | Routes are stored as compressed track files with a small index in the database (11.4), recorded only with explicit permission and visible recording state |
| Presentation | A route draws as a single Orange line on a restrained map; a scrubber and transport sit in glass controls (4.5); speed and elevation are optional overlays |
| Privacy | Start and end can be trimmed before sharing; home location can be hidden by a radius the owner sets |
| Reduce Motion | The route appears fully drawn; scrubbing still works |
| Battery | Recording uses the lowest accuracy that meets the feature; background recording stops on a visible user action or a low-battery threshold (10.7) |
| Acceptance | A 60-minute recorded drive adds no more than the battery budget in 15.3 on the reference device (measured, not assumed) |

### 5.9 Year in the Garage

| Aspect | Specification |
| --- | --- |
| Purpose | A yearly recap that is useful before it is pretty |
| Content | Total cost, distance, services done, most expensive item, cost per kilometer, fuel economy trend, documents that expired or renewed |
| Format | A paged story of five to seven cards with the same hero-numeral rule; each card has a text equivalent |
| Sharing | Optional card export to the photo library or share sheet, with currency and plate masked by default |
| Incomplete data | A period with sparse records says so ("Fuel logged on 4 of 12 months") and never extrapolates |
| Reduce Motion | Cards page with a 150 ms cross-fade |
| Acceptance | Every figure on every card is traceable to records through a Show records link; test fixture year produces known totals to the cent |

### 5.10 Showroom and share cards

| Aspect | Specification |
| --- | --- |
| Purpose | Present a vehicle beautifully for the owner and for sharing |
| Showroom | Dark environment with slow turntable of the best available hero: 3D model (Tier 2, where an asset exists), Studio-Lift photo, or Blueprint Line on a dark plane |
| Share cards | Rendered offline to an image; the owner chooses what appears; plate and VIN are masked by default |
| Service Passport | A structured, read-only export of selected records (SH11) that a buyer can read without the app; ownership claims are stated as owner-reported unless a document is attached |
| Reduce Motion | Turntable is replaced by three still angles |
| Acceptance | Share output is verified free of hidden metadata (EXIF location, plate text) by an automated check on the exported file |

## 6. Motion, haptics and sound system

Motion in GARAGE. behaves like a mechanism: things detent, ratchet, sweep and stamp. This section extends the v1.1 duration table with spring parameters, sequencing, interruption and Reduce Motion rules. Where a v1.1 duration differs from a value here, the difference is recorded in 21.1. All values are design targets (Plan); they are tuned on device in the Hero Slice and then frozen in the GarageMotion package (11.6).

### 6.1 Principles

1. **Motion reports state.** Nothing animates unless something real changed.
2. **Springs for objects, curves for data.** Things the owner can touch use springs; values that sweep use a fixed ease-out curve.
3. **Always interruptible.** Any animation can be redirected by a new touch from its current position and velocity, never restarted.
4. **One hero per moment.** At most one expressive animation runs at a time; supporting motion is subordinate and under 200 ms.
5. **Quiet at rest.** No looping or ambient animation. Idle screens consume no animation frames.
6. **Never the only signal.** Every animated change has a static, textual or haptic equivalent.

### 6.2 Motion tokens

Spring parameters use the duration and bounce form (perceptual duration in seconds, bounce from 0 to 1). The exact SwiftUI API spelling is confirmed against the iOS 26 SDK in M01 (Unverified); the values are what matter.

| Token | Type | Duration | Bounce or curve | Used for |
| --- | --- | --- | --- | --- |
| Detent | Spring | 0.22 s | bounce 0.00 | Digit wheel snap, toggle, chip select |
| Settle | Spring | 0.45 s | bounce 0.15 | Hero placement, sheet landing, stamp press |
| Ratchet | Spring | 0.32 s | bounce 0.08 | Numeral digit roll, list reorder |
| Rise | Spring | 0.38 s | bounce 0.10 | Contextual sheet and card entry |
| Sweep | Curve | 0.70 s | cubic-bezier 0.2, 0.8, 0.2, 1 | Gauge arcs, chart bars and lines |
| Draw | Curve | 0.90 s | cubic-bezier 0.3, 0.0, 0.2, 1 | Blueprint Line stroke draw-on |
| Relight | Curve | 1.20 s | ease-out, then 0.4 s ease-in to rest | Marker highlight after service |
| Shutter | Curve | 0.26 s | cubic-bezier 0.4, 0, 0.2, 1 | Studio-Lift reveal wipe |
| Fade | Curve | 0.15 s | ease-in-out | All Reduce Motion substitutions |
| Micro | Curve | 0.12 s | ease-out | Press states, chip highlight |

Distance tokens: switch slide 24 pt, sheet rise 32 pt, card parallax maximum 8 pt. Parallax is never applied to text.

### 6.3 Haptics

Haptics are authored, sparse and always paired with a visual or textual change. They use the system feedback APIs for simple cases and Core Haptics only for the Odometer Wheel and Stamp, where a custom pattern is justified. Device support is checked at runtime; absence of haptics never removes information.

| Event | Pattern | Rules |
| --- | --- | --- |
| Wheel digit detent | Light transient | Maximum 12 per second; extra detents during a fast flick are coalesced |
| Wheel rollover | Medium transient | Always fires, even when ticks are coalesced |
| Service stamp | Transient plus a short soft tail (about 60 ms) | Fires only after the durable write |
| Marker relight | Soft transient | Once per service, not per marker |
| Vehicle switch | Selection feedback | Once at commit, not during drag |
| Destructive confirm | Warning | Only when the destructive action is confirmed |
| Error | Error notification feedback | Only for blocking errors |
| Drive start or stop | Success or standard impact | Only on explicit owner action |

The master Haptics switch in Settings (PR19) disables all custom patterns; system haptics then follow the system setting. Haptic parity: every haptic-bearing interaction is fully usable with haptics off.

### 6.4 Sound

Sound is opt-in and off by default. Five sounds exist, each under 400 ms, authored as original audio (no licensed samples), mixed to sit below system alerts, and played with the ambient audio category so they never interrupt the owner's music. They respect the silent switch and Focus modes.

| Sound | Event | Character |
| --- | --- | --- |
| Tick | Wheel detent | Dry mechanical click |
| Detent | Rollover and toggle | Slightly lower, heavier click |
| Relight | Marker relight | Soft rising tone |
| Stamp | Service stamp | Short percussive thud |
| Start | First reveal and showroom open | Brief resolved tone |

### 6.5 Choreography and sequencing

Sequences are authored as named timelines and never improvised in views. Each timeline lists start offsets, owners and an end state; skipping any timeline jumps to its end state.

| Sequence | Timeline (offsets from t0) | End state |
| --- | --- | --- |
| First reveal (5.6) | 0 ms draw on outline (Draw, 900); 900 ms name and odometer fade in (Fade); 1,500 ms first marker prompt rises (Rise); 2,400 ms settle haptic | Drawing complete, action available |
| Service stamp (5.7) | 0 ms write; on success: stamp Settle; 120 ms marker Relight begins; 200 ms numeral Ratchet; 420 ms haptic tail ends | Record saved, state recalculated |
| Vehicle switch (5.5) | 0 ms outgoing markers fade (Micro) and slide 24 pt; 120 ms incoming Draw begins (450 ms); 200 ms numeral Ratchet | Incoming vehicle shown |
| Studio-Lift reveal (5.2) | 0 ms original photo; 100 ms Shutter wipe reveals lifted subject; 360 ms contact shadow fades in (Fade) | Studio hero shown |
| Recap card advance (5.9) | Card exit Settle (450 ms); next numeral count-up over Sweep (700 ms) | Next card shown |

Stagger rule: lists and chips enter with a 24 ms stagger, capped at 8 items; beyond that, the rest appear with the last item.

### 6.6 Gestures, response and interruption

| Rule | Specification |
| --- | --- |
| Touch response | Visual response begins within one frame of touch-down; no delay before a press state |
| Drag tracking | Elements track the finger 1:1 with no spring lag during a drag; springs apply only on release, carrying the release velocity |
| Retargeting | A new gesture during an animation retargets from the current value and velocity |
| Cancel | A drag that ends below a threshold returns with Settle; thresholds are 30 percent of travel or a velocity above 600 pt/s (tuned on device) |
| Edge back | System edge-swipe back is never blocked or restyled |
| Scroll and wheel | Wheels capture vertical drags only inside their frame, so page scrolling is never trapped |
| Conflicts | Horizontal vehicle swipe yields to system edge gestures and to horizontally scrolling content below the hero |

### 6.7 Reduce Motion and related settings

| Setting | Behavior |
| --- | --- |
| Reduce Motion on | All draws, wipes, rolls, parallax and turntables are replaced by a 150 ms Fade or by the static end state; sheets use the system's reduced transition; no autoplay of any kind |
| Prefer Cross-Fade Transitions | Navigation transitions use cross-fade |
| Reduce Transparency, Increase Contrast | Custom glass becomes opaque with a strong hairline; all glass text passes contrast without blur (4.5) |
| Low Power Mode | Replay overlays and showroom turntable pause; Blueprint Line shows its static state; background recording follows 10.7 |
| Haptics off | Parity per 6.3 |
| Sound off | Default |

The in-app Motion setting offers Full, Reduced and System; System follows the OS. Reduced never removes information, only expression.

### 6.8 Motion QA and acceptance

| Check | Method | Target |
| --- | --- | --- |
| Frame pacing | Instruments animation hitches on reference devices, release build | No sustained hitch on any signature sequence (threshold set from measured baseline in M01) |
| Interruption | UI test performs a second gesture at 25, 50 and 75 percent of each sequence | End state correct; no stale values |
| Reduce Motion parity | Scripted run of every sequence with Reduce Motion on | Each has a static or fade equivalent; no information lost |
| Haptic parity | Run with haptics off | Every flow completes |
| Review | Video capture at 60 fps reviewed by design against this section | Each sequence matches its timeline within one frame of tolerance (Estimate; refine after M01) |

No timing in this section is Verified until captured on a physical device. Simulator results do not count for haptics or frame pacing.

## 7. Graphics, 3D and Blender pipeline

The vehicle hero is delivered in three tiers so that every owner gets a polished result on day one and no tier depends on a licensed model. A tier is chosen per vehicle at runtime from what exists; the owner can override it.

### 7.1 Asset tiers

| Tier | Hero | Needs | Honesty label | Launch status |
| --- | --- | --- | --- | --- |
| 0 | Studio-Lift of the owner's photo (5.2) | One owner photo | Owner's photo | Launch |
| 1 | Blueprint Line parametric drawing (5.1) | Body type | Body type, generic | Launch, default for every vehicle |
| 2 | RealityKit 3D showroom model | An authored asset | Archetype or exact model, as labeled | Launch with original archetypes; exact models conditional on rights |

Fallback chain: Tier 2 asset missing or unsupported, then Tier 0 if a photo exists, then Tier 1. A vehicle never shows an empty hero.

### 7.2 Launch 3D scope

Launch Tier 2 is a set of original, unbranded archetype models, not real manufacturer models: city hatchback, sedan, SUV, pickup, coupe, motorcycle (Assumption: six archetypes; the list is confirmed against owner-interview vehicle mix in M00). Each carries a body-color parameter and a small set of wheel and stance variants. Exact-make-and-model assets are an extended module (2.4) and ship only when design rights, trademark use and licensing are cleared (21.3). Manufacturer badges, logos and distinctive protected trade dress are never reproduced; where a real model is approximated, the label says archetype.

### 7.3 Authoring pipeline

| Stage | Tool | Output | Gate |
| --- | --- | --- | --- |
| Reference and blockout | Blender | Proportion-accurate blockout from original sketches | Silhouette review against the Blueprint Line for the same body type |
| Modeling | Blender | Clean quad-based mesh, named parts (body, glass, wheels, trim, lights) | Triangle budget (7.5), no n-gons on curved surfaces, correct normals |
| UV and materials | Blender | Non-overlapping UVs, PBR materials: base color, roughness, metallic, normal | Material slot budget (7.5), texture size cap |
| Export | Blender USD export | USD or USDZ with named prims | Opens in Reality Composer Pro and Xcode without warnings |
| Validation | Apple USD tooling, scripted | Pass or fail report | Scripted check in CI (18.1): file size, prim names, material count, triangle count |
| Integration | RealityKit | Loaded entity with a body-color parameter | On-device render check on reference devices |

Naming and structure are fixed so the app can recolor the body, hide variants and place the car on the studio plane without per-model code. A part named `Body_Paint` takes the owner's color; `Glass`, `Wheel_*` and `Trim` are fixed. Source `.blend` files, textures and scripts live in a dedicated assets repository with a manifest recording author, date, tool versions and license for every file.

### 7.4 Tooling verification status

| Item | Status | Detail |
| --- | --- | --- |
| Blender on the connected computer | Presence observed in this session | Blender appeared among the applications on the device linked to this session (Verified presence). Its version, whether it runs headless, its USD export options and any add-ons were not tested (Unverified) |
| Xcode on the same computer | Presence observed | Installed version not confirmed (Unverified). Apple's release notes list Xcode 27.1 as the current release; Xcode 27.2 appears only as beta notes in pages I opened, so 27.2 is not confirmed |
| macOS requirement | Per Apple notes | Xcode 27.1 requires macOS Tahoe 26.6 or later per its release notes; the owner's Mac version is not verified |
| Blender to USDZ round trip | Not tested | Must pass the M01 spike (17.2): export one blockout, open in Reality Composer Pro, render on a physical device |

No claim in this plan assumes a specific Blender version. If the spike fails (export defects, material loss), the fallback is the USD conversion path through Apple tooling, then glTF to USDZ conversion, then, as a last resort, an SCNScene-free procedural model built from RealityKit mesh primitives for the archetype set.

### 7.5 Render tiers and budgets

The oldest supported device is an iPhone 11 class phone, since iOS 26 and iOS 27 share the same supported list ([MacRumors](https://www.macrumors.com/2026/09/09/which-iphones-support-every-ios-27-feature/)). Budgets are Estimates and are replaced by measured values in M01.

| Budget | iPhone 11 to 13 class | Newer devices |
| --- | --- | --- |
| Triangles per hero model | 40,000 | 80,000 |
| Material slots | 4 | 6 |
| Texture size | 1,024 px | 2,048 px |
| USDZ size on disk | 6 MB | 12 MB |
| Showroom memory | 150 MB | 250 MB |
| Frame rate in showroom | 60 fps target, 30 fps acceptable floor with a quality step-down | 60 fps, ProMotion where available |
| Thermal | Quality steps down at serious thermal state; rendering pauses at critical | Same |

Quality steps: reflections off, shadow resolution halved, then turntable replaced by stills (6.7). The step is announced by a small neutral label, never silent.

### 7.6 Lighting and environments

Two original studio environments are authored: Porcelain (high-key, soft overhead, neutral floor) and Midnight (low-key, rim lights, dark floor). Environment maps are created in-house and recorded in the asset register. Reflection and shadow are computed, not baked into the owner's photo. The contact shadow under a Studio-Lift photo is a soft computed ellipse matched to the lifted silhouette's base.

### 7.7 Illustration and icon set

| Asset | Count (Estimate) | Format |
| --- | --- | --- |
| Component glyphs (engine, brakes, tires, battery, fluids, filters, lights, suspension, body, interior) | 40 | SF Symbols custom symbol format with weights, rendering modes |
| Body type glyphs | 10 | Same |
| Fuel and charging glyphs | 8 | Same |
| Empty-state illustrations | 12 | Vector, single stroke weight, theme-aware |
| App icon and marks | 2 candidates | Chosen by test (3.3) |

All glyphs have accessibility labels written with the glyph, not later.

### 7.8 Provenance and licensing

Every asset has a manifest entry: source, author, date, tool versions, license, derivative status and approval. Fonts, sounds, environment maps and illustrations follow the same rule. No asset enters a release build without an entry; CI checks the manifest against the bundle (18.1). Photographs of public figures are never used. Third-party sample content is labeled as sample content.

### 7.9 Acceptance

| Check | Target |
| --- | --- |
| Every archetype passes the scripted USD validation | 100 percent |
| Every archetype renders in both environments on iPhone 11 class and a current device | Frame budget in 7.5 or documented step-down |
| Body-color change is correct on every archetype | Visual review, all supported colors |
| Fallback chain exercised | Test deletes the asset, then the photo; hero never empty |
| Manifest complete | CI passes; manual audit before submission |

## 8. Features and Apple ecosystem

Features are grouped by module and tagged Launch, Extended or Conditional, matching 2.4. Everything not tagged Launch has its own gate and does not block release.

### 8.1 Feature catalogue

| Module | Launch features | Extended or conditional |
| --- | --- | --- |
| Vehicles | Add, edit, archive vehicles; body type, fuel type, identifiers (VIN optional, free-text plate and registration), photos, odometer and unit; demo garage; collection view | Exact-model identification, licensed spec databases |
| Maintenance | Task templates by body and fuel type; interval by distance, time or both; earliest-due engine; completion records with cost, notes, attachments; deferred and not-applicable states | Licensed manufacturer schedules, verified workshop records |
| Expenses | Fuel, charging, service, insurance, tax, parking, tolls, other; categories, split by vehicle; monthly and yearly totals, cost per distance | Automatic bank or card import (not planned) |
| Fuel and energy | Fill-up and charge logs, partial fills, economy calculation with stated method | Station and tariff integrations |
| Documents | Local protected vault, scan with edge detection, expiry dates, reminders, replace and archive | Encrypted cross-device vault after validation |
| Reminders | Distance, date and document reminders with a bounded schedule (10.8) | Smarter timing suggestions |
| Drives and parking | Optional recording, replay, trim, privacy radius, parking pin and timer | Route discovery, shared routes |
| Insights | Period summaries, charts with accessible summaries, Year in the Garage | Comparisons with anonymous aggregates (not planned) |
| Showroom and cards | Three tiers (7.1), share cards, identity card | Wider exact-model library |
| Service Passport | Selective export of records as a structured read-only document | Verified recipient transfer |
| Settings and data | Units, currency, appearance, motion, haptics, sound, export, import, delete all, backup status | Additional languages |
| Workshops, parts, community | Manual notes and supplier records | Real partner catalogs, booking, public profiles and clubs |

### 8.2 Friction reducers

Data entry is the main reason logging apps are abandoned (2.2), so these are launch features, not polish.

| Reducer | Behavior | Fallback |
| --- | --- | --- |
| Quick-add | One sheet from anywhere: odometer first, then type, then optional cost; last-used defaults prefilled and visible | Full form one tap away |
| Odometer photo | Camera and on-device text recognition proposes a reading the owner confirms | Odometer Wheel or numeric field |
| Receipt scan | Capture a receipt; amount and date are proposed, never saved without confirmation | Manual entry with the image attached |
| Repeat last | One tap to repeat the previous fill-up or service with a new date and odometer | Standard form |
| Drive-derived estimate | The odometer estimate adds recorded distance since the last reading and is labeled Estimated (10.2) | Estimate hidden when recording is off |
| Notification actions | Mark done or snooze from the notification without opening the app | Open the item |
| Import | CSV import with a column-mapping step and a dry-run report before anything is written | Manual entry |
| Natural-language entry | "Oil change 45,200 km 8,500 rupees" fills the form for confirmation, where the on-device model is available (8.3) | Standard form |

Every proposal from recognition or language models is shown for confirmation. Nothing proposed is saved automatically.

### 8.3 On-device intelligence

Intelligence is optional and local. It uses Apple's on-device model framework and text recognition only where the device and region support them; availability is checked at runtime and the feature is hidden, not broken, when absent. Exact framework API names and iOS 27 changes are confirmed against Apple documentation in M01 (Unverified).

| Use | Rule |
| --- | --- |
| Parsing typed or spoken entries into a record | Output must validate against the same rules as the form; invalid output is discarded |
| Summarizing a period in plain language | Summary cites the records it used and is generated on device; no raw record leaves the device |
| Suggesting a task template | Suggestions come from the template library, never invented intervals |
| Prohibited | Diagnosing faults, estimating vehicle health, predicting failures, giving safety or legal advice, or answering questions about the vehicle's mechanical condition |

If the model is unavailable, every feature above has a manual path. There is no cloud model call in this plan.

### 8.4 Privacy tools in the product

| Tool | Behavior |
| --- | --- |
| Plate and VIN masking | On by default in every share output (5.2, 5.10) |
| Location privacy | Home radius, trimmed start and end, per-share route removal |
| Metadata stripping | Exports remove EXIF location and device identifiers |
| Data export | Complete export of the owner's data in open formats at any time, free |
| Delete all | A named destructive confirmation; also removes iCloud data the app created if sync is on, with the scope stated before confirm |

### 8.5 Apple ecosystem integrations

Limits below come from Apple's documentation as I know it and are re-verified in M01 before any design depends on them.

| Surface | Launch scope | Constraint or note |
| --- | --- | --- |
| Widgets | Small: hero numeral and item name. Medium: vehicle drawing with numeral and next two items. Lock Screen accessories: circular gauge, inline text | Data is read from a shared container snapshot; timelines are bounded and the widget shows a stale label when the snapshot is old |
| Live Activities and Dynamic Island | Active drive recording only: distance, elapsed time, stop control | Activity duration is limited by the system; the app ends it cleanly and falls back to a normal notification on unsupported devices (Unverified: exact limits, confirm in M01) |
| App Intents and Shortcuts | Log fuel, add service, set odometer, what is due next | Each intent has the same validation as the app; intents never write without required fields |
| Siri | Phrases for the four intents through App Shortcuts | Intent reliability depends on system behavior; no feature relies on Siri alone |
| Spotlight | Vehicles and non-sensitive record titles | Documents and vault contents are never indexed |
| Control Center control | Quick-add odometer | Optional; opens the quick-add sheet |
| Share extension | Accept images and PDFs into the vault or a record | Processed locally |
| Focus filters | Hide reminders for a vehicle during a Focus | Optional |
| Apple Watch | Not a launch commitment (2.4); extended module with glance and quick log | Separate target; its own gate |
| CarPlay | Not assumed eligible | Requires an entitlement from Apple and an approved category; the plan does not depend on it |
| iCloud | Optional sync via CKSyncEngine (11.5) | Off by default; cost and conflict rules in section 11 |
| Maps | MapKit for replay and parking | No third-party map SDK |
| Notifications | Local, bounded by the 64-pending window (10.8) | Time-sensitive level used sparingly and only for due-today items |

### 8.6 Conditional modules and their gates

| Module | Gate before any build | Owner of the gate |
| --- | --- | --- |
| Exact-model 3D | Rights and trademark review, asset manifest complete | You, with legal advice |
| OBD-II diagnostics | Tested adapter list, Bluetooth permission copy, a rule that no fault interpretation is shown without an authoritative source | You |
| Workshops and booking | A real partner and a signed data agreement | You |
| Parts fitment | A licensed catalog | You |
| Community | Moderation plan, reporting flow, age rules, App Store review readiness | You |
| CarPlay | Apple entitlement approval | Apple |

A module that does not pass its gate is not built and its entry points are not shown.

## 9. Information architecture and navigation

The v1.1 five-tab structure is kept: it matches the mental model of an owner (my car, its care, my drives, my costs, my settings) and each tab has one dominant purpose. Search, quick-add, scan and reminders are contextual actions, never extra tabs.

### 9.1 Primary tabs

| Tab | Purpose | Root screen | Dominant element |
| --- | --- | --- | --- |
| Garage | The vehicle itself: hero, identity, collection, showroom | GA01 | Kilometers to next due item (5.4) |
| Care | Maintenance, service history, odometer, workshops, parts | CA01 | Earliest-due task and status sections |
| Drives | Journal, recording, replay, parking | DR01 | Distance in the selected period |
| Insights | Costs, fuel and energy, reports, recaps | IN01 | Period total with completeness |
| You | Profile, settings, vault entry, Pro, help | PR01 | Plan and sync status in plain words |

The vault is reached from Garage (vehicle documents) and from You (security), both leading to VA01 behind the unlock gate. The tab bar and navigation bars are system components (4.5).

### 9.2 Navigation rules

| Rule | Specification |
| --- | --- |
| Stacks | One independent navigation stack per tab; switching tabs never resets another tab's stack |
| Tab reselect | Tapping the active tab pops to its root; tapping again scrolls to top |
| Restoration | Selected tab, vehicle, stack and in-progress form drafts are restored after relaunch or termination; a draft older than 7 days prompts before reuse (Assumption) |
| Sheets and pushes | Push for browsing deeper into the same subject; sheet for a self-contained task with a clear finish (add, edit, filter, share); full-screen cover only for scanner, replay and showroom |
| Close controls | Every sheet and cover has an accessible Close or Cancel; dismissing with unsaved changes asks to keep or discard |
| Destructive actions | Named confirmation stating what is removed and what is kept |
| Back | System edge swipe is never blocked; custom gestures yield (6.6) |
| Unavailable features | Never routed to; entry points are absent, not disabled, unless explaining why helps (8.6) |
| Active vehicle | One active vehicle across tabs; the switch is available from the Garage hero and from a compact picker in every tab's navigation bar |

### 9.3 Route map

| Tab | Routes (screen IDs) |
| --- | --- |
| Garage | GA01 hero; GA02 collection; GA03 showroom; GA04 profile; GA05 edit; GA06 add; GA07 gallery; GA08 identity card; GA09 appearance; GA10 ownership history; GA11 archive; GA12 delete; GA13 Studio-Lift editor; ST01 to ST11 studio, entered from GA03 and GA09 |
| Care | CA01 overview; CA02 anatomy; CA03 component; CA04 schedule; CA05 add task; CA06 timeline; CA07 detail; CA08 add service; CA09 edit service; CA10 odometer history; CA11 update odometer; CA23 odometer capture; CA12 tires; CA13 battery; CA14 inspection; CA15 and CA16 workshops; CA17 and CA18 parts; CA19 reminders; CA24 reminder schedule status; CA20 to CA22 diagnostics (conditional) |
| Drives | DR01 journal; DR02 setup; DR03 active; DR04 paused; DR05 summary; DR06 detail; DR07 replay; DR08 editor; DR09 manual trip; DR10 gallery; DR11 parking; DR12 share; DR13 saved routes; DR14 discovery (extended) |
| Insights | IN01 overview; IN02 to IN05 expenses; IN06 and IN07 fuel; IN08 and IN09 charging; IN10 cost analysis; IN11 efficiency; IN12 comparison; IN13 budgets; IN14 report; IN15 monthly recap; IN16 annual recap |
| You | PR01 to PR20 settings and support; VA01 to VA10 vault (also reached from Garage); PR21 vault recovery key |
| Cross-tab | SH01 search; SH02 quick-add; SH03 notification center; SH04 permission explanation; SH05 offline status; SH06 sync conflict; SH07 file import; SH08 export preview; SH09 recovery; SH10 update information; SH11 Service Passport; OB01 to OB12 first run |

A diagram of this structure follows in 9.7.

### 9.4 Deep links and intents

There is no backend at launch, so links are an app URL scheme plus App Intents, not web links. Every route is resolved by one router that validates before navigating.

| Validation | Behavior |
| --- | --- |
| Vehicle ownership | The target vehicle must exist locally and not be archived unless the link says archive; otherwise a safe fallback to GA02 with an explanation |
| Vault lock | Any VA route requires unlock; the link is held and resumed after success; failure leaves the user on the previous screen |
| Parameters | Typed and range-checked; malformed input never writes state |
| Notifications | A notification opens the exact item or, if deleted, SH03 with a note; it never opens a blank screen |
| Widgets and Controls | Open the relevant sheet or screen; stale widget data is reconciled on open |

Universal links are added only if a web presence and domain association file are provided later (21.3).

### 9.5 Contextual actions

| Action | Entry points | Behavior |
| --- | --- | --- |
| Search (SH01) | Garage, Care and Insights navigation bars | Searches local records and permitted metadata; locked vault content is never searched |
| Quick-add (SH02) | Floating control on Garage, Care, Drives; Control Center and Shortcuts | Chooses record type with the active vehicle prefilled; cancel preserves everything |
| Scan | Quick-add, vault, odometer entry | System document capture or text recognition, permission asked at first use only |
| Reminders | Care overview, notification center, system notifications | Completed, snoozed or deferred in place |

### 9.6 Primary journeys

Tap counts are design targets, counted from app launch with the vehicle already added.

| Journey | Steps | Target |
| --- | --- | --- |
| Log fuel | Quick-add, Fuel (last values prefilled), confirm odometer on the wheel or by photo, Save | 4 taps, under 15 s median (Estimate) |
| Complete a service | Notification action or Care overview item, Mark done, confirm date and odometer, optional cost, Save with stamp | 4 taps without a cost, 6 with |
| Add a document | Vault unlock, Add, Scan or import, review, category and expiry, Save | Under 60 s median (Estimate) |
| Check what is due | Open app | 0 taps: hero numeral and name are visible |
| Replay a drive | Drives, select journey, Replay | 3 taps |
| First run | Welcome, body type and name, odometer, first task, reveal | Under 90 s median (5.6) |

### 9.7 Structure diagram

[embedded content: sitemap, five tabs plus cross-tab and extended surfaces]

Garage is the home tab; every one of the 149 IDs is placed once in this map, with first run (OB) and the extended band (EX) shown apart from the tabs, and the dashed band is excluded from launch builds.

## 10. Functional engineering rules

These rules are the behavioral contract for the domain layer. Each is deterministic and testable with fixtures (16.2). Numeric thresholds marked Assumption are product defaults to be confirmed in beta.

### 10.1 Principles

1. **Local first.** Every launch workflow works offline and without an account.
2. **Events are truth, state is derived.** Records are immutable events; totals, statuses and the hero numeral are recomputed from them and can be rebuilt (11.4).
3. **Idempotent writes.** Every create carries a client-generated identifier; a repeated save yields one record.
4. **Unknown is a state.** Missing data is shown as unknown, never as zero, never as a guess.
5. **No silent conversion.** Units and currencies are preserved as entered; conversions are displayed, never applied behind the owner's back.

### 10.2 Odometer and maintenance engine

**Odometer readings.** A reading stores value, unit, instant, source (manual, photo-confirmed, imported, correction) and an optional note. Canonical storage is integer meters (1 mile = 1.609344 km exactly), with the entered value and unit kept for display.

| Case | Rule |
| --- | --- |
| Normal | New reading is at or above the latest confirmed reading |
| Lower reading | Blocked until the owner chooses Correct the previous reading or Odometer replaced; both are recorded with a reason |
| Replacement | Starts a new segment with an offset; distance totals sum segment deltas so lifetime distance continues |
| Large jump | A warning appears when the implied average exceeds 1,500 km per day since the last reading (Assumption); never blocks |
| Estimated reading | Last confirmed reading plus recorded drive distance since; labeled Estimated everywhere; never stored as a reading unless the owner confirms it |

**Task state.** A task has a distance interval, a time interval, or both, a baseline (last completion or the owner's stated starting point) and a lead time.

| State | Condition |
| --- | --- |
| Unknown | No baseline, or interval missing |
| Scheduled | Both limits are ahead of the lead window |
| Due soon | Either limit is inside its lead window (default: 10 percent of the interval or 30 days, whichever limit applies; Assumption) |
| Overdue | Either limit has passed |
| Deferred | Owner postponed to a stated date or reading; the interval itself is unchanged |
| Not applicable | Owner marked it; excluded from calculations, retained in history |

**Binding limit.** For a task with two limits, the limit with the smaller remaining fraction (remaining divided by interval) binds; its native unit is displayed.

**Earliest-due rule (hero numeral).** Among tasks that are not unknown, deferred or not applicable, the hero item is the one with the smallest remaining fraction; overdue items (fraction at or below zero) come first, most overdue first. Ties break by task name, then identifier, so the result is deterministic. The numeral shows the binding limit in its native unit (kilometers, miles or days). With no eligible task, the hero shows the odometer and the Add first task action (3.4).

Completing a task writes a completion event; the next baseline is that event's date and odometer. Editing a past completion recalculates forward with a preview (CA09) and cancels cleanly.

### 10.3 Units and currency

| Rule | Specification |
| --- | --- |
| Amounts | Decimal with ISO currency code; never floating point |
| Display currency | A preference for formatting only; each record keeps its own currency |
| Totals | Reported per currency; combined totals appear only when the owner supplies a rate for the period, labeled with the rate and its date |
| Volume and economy | Liters or gallons (US or UK stated), km per liter, liters per 100 km, miles per gallon with the gallon type shown |
| Locale | Number and date formatting follow the system locale; entry accepts the locale's decimal separator |
| Rounding | Round half up at display only; storage keeps full precision |

### 10.4 Fuel, energy and cost analytics

| Metric | Method |
| --- | --- |
| Fuel economy | Full-to-full: distance between two full fills divided by fuel added at the second, with partial fills accumulated into the next full fill; the first fill is a baseline only |
| Missed fill | An interval with a flagged gap is excluded and labeled |
| EV efficiency | Energy delivered per distance between sessions, labeled as charging energy, never as driving energy (IN08) |
| Cost per distance | Total of selected cost categories divided by distance over the same period and vehicle; hidden when distance is unknown |
| Division by zero | Shown as Not enough data, never zero or infinity |
| Incomplete period | Charts and totals state the coverage (for example Fuel logged on 4 of 12 months) |

Each formula has a fixture with hand-computed expected values (16.2).

### 10.5 Dates and time

Events store a UTC instant plus the IANA time zone identifier where they occurred. Due and expiry dates are calendar dates without a time, interpreted in the vehicle's home time zone and valid through the end of that local day. Daylight-saving changes cannot move a due date. Date pickers never allow an expiry before the issue date.

### 10.6 Vault and recovery key

| Aspect | Specification |
| --- | --- |
| Scope | Documents, scans and their extracted fields |
| At rest | Each file is encrypted with a random per-file key (authenticated encryption through CryptoKit); per-file keys are wrapped by a vault master key |
| Master key | Stored in the Keychain with a this-device-only accessibility class and an access control requiring biometry or device passcode through LocalAuthentication; it is not synced and not included in device backups |
| Recovery key | A random 256-bit key shown once as grouped characters and as a QR image, never stored in plain form on the device; the master key is also wrapped with it and the wrapped copy is stored with the vault metadata |
| Setup | Before the first document is added, the owner is shown the recovery key and must confirm it by re-entering the last two groups; skipping is allowed only after a plain-language warning, and the vault shows a persistent Recovery key not saved notice |
| Recovery | On a new device or after a restore, entering the recovery key unwraps the master key; three failures add an increasing delay |
| Honest limits | If the device is lost or restored without the master key and the recovery key is lost, the documents cannot be recovered by anyone, including the developer; this is stated in setup and in PR09 |
| Data protection | Files use the strongest file protection class compatible with the features (open only while unlocked) |
| Hygiene | No unprotected temporary copies; thumbnails are generated in memory or stored encrypted; the app switcher snapshot hides vault content |
| Cross-device vault | Not a launch feature; considered after a validated key-distribution design (21.3) |

This is a security design to be reviewed, not a claim of unbreakable security; the review gate is in 12.4.

### 10.7 Drive recording and parking

| Rule | Specification |
| --- | --- |
| Permission | Location requested at first use only, with While Using access; background updates use the system indicator; Always access is not requested |
| Visible state | A persistent in-app and system indicator while recording; Live Activity where supported (8.5) |
| Sampling | A distance filter of about 10 m with an accuracy cap; fixes worse than 50 m horizontal accuracy are discarded (Assumption, tuned in M01) |
| Storage | Points are appended to a checksummed track file in the app container at regular checkpoints; a database row indexes it; a crash loses at most the last checkpoint interval |
| Gaps | Missing segments are drawn as gaps and counted in the summary, never interpolated |
| Limits | Recording prompts to continue at 12 hours and stops at low battery threshold with a notice (Assumption) |
| Privacy | Home radius and trimming apply before any export; EXIF and device identifiers are stripped |
| Parking | A pin with optional timer; the timer ends its notification or activity cleanly |

### 10.8 Notification scheduling

iOS limits the number of pending local notifications per app; I believe the limit is 64 but have not confirmed it for iOS 26 or 27 (Unverified, confirm in M01). The design does not depend on the exact figure; it keeps a budget below it.

| Rule | Specification |
| --- | --- |
| Window | Schedule the nearest-due reminders up to a budget of 40 (Assumption), leaving headroom for snoozes and one-off items |
| Fairness | Each active vehicle is guaranteed at least 6 slots before the rest are filled by due order |
| Reconcile | The full set is recomputed and diffed on launch, on foreground, after any record change, and in background opportunities; stale requests are removed |
| Beyond the window | Items appear in CA24 as Queued with their expected scheduling date; the owner sees which reminders are armed and which are queued |
| Distance reminders | The system cannot fire on odometer values, so these fire from an estimated date based on recent driving; copy says so and prompts for an odometer update |
| Delivery claims | The app never states a notification was delivered; SH03 lists reminders as scheduled, shown or completed from evidence it has |
| Time-sensitive level | Used only for documents expiring today and tasks overdue by more than the lead time; otherwise standard |
| Actions | Mark done, Snooze, Open; each action validates the same rules as the app |

### 10.9 Subscriptions

| Aspect | Specification |
| --- | --- |
| Framework | StoreKit 2 with locally verified transactions |
| Products | Monthly and annual auto-renewing subscriptions in one subscription group; prices come only from localized product data, never hard-coded |
| Entitlement | Derived from current entitlements; transaction updates are observed for the app's lifetime; transactions are finished after the entitlement is applied |
| Offline | The last verified entitlement and its expiry are cached; features remain available until that expiry without a network, then revert gracefully |
| Restore | An explicit Restore action reconciles with the App Store (PR12) |
| Paywall | States price, period, renewal and cancellation terms, restore, and links to terms and privacy; no countdown pressure, no pre-checked trial, accessible close |
| Downgrade | Rules in 2.5; history stays readable, exportable and deletable |
| Test | Local StoreKit configuration for development, TestFlight sandbox for integration, App Store Connect products created only after approval |

### 10.10 Import and export

| Aspect | Specification |
| --- | --- |
| Export formats | A versioned archive (JSON with attached files), per-table CSV, and PDF report; available to every owner, always free |
| Import | Select an archive or CSV, validate schema version and size limits, map columns, show a dry-run report with counts and duplicates, then commit atomically or roll back |
| Rejection | Malformed, oversized or unknown-version input is rejected with a reason and no partial state |
| Redaction | Plate, VIN, location and contact fields are redacted by default in share outputs and optional in full backups, with a clear label |

## 11. Technical architecture

The architecture is local-first, modular and dependency-light. The domain layer is pure Swift with no UI or framework imports so the rules in section 10 are testable in isolation, and every external effect (clock, location, notifications, storage, sync) sits behind a protocol.

### 11.1 Platform and toolchain

| Item | Decision | Evidence |
| --- | --- | --- |
| IDE and SDK | Xcode 27.1 build 27A9275 (15 Oct 2026) | Verified in [Xcode 27.1 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-27_1-release-notes.md); requires macOS Tahoe 26.6 or later per those notes |
| Language | Swift 6.4 toolchain, Swift 6 language mode, strict concurrency checking on from day one | Version from the same release notes; strict-mode migration effort is an Estimate |
| UI | SwiftUI only; UIKit used only behind a representable where SwiftUI has no equivalent (document scanner, share sheet) | Plan |
| Deployment target | iOS 26.0 minimum, iOS 27 as the primary design and test target | iOS 27 supports the same iPhone list as iOS 26 (7.5); Xcode 27.2 not confirmed |
| Devices | iPhone only at launch; layouts adapt for large sizes and the foldable simulator (4.4) | Plan |
| Third-party runtime dependencies | None at launch | Policy in 11.8 |

Any API named in this plan whose availability on the iOS 26.0 floor is not confirmed carries an Unverified tag and is checked in M01 with `#available` guards and a fallback.

### 11.2 Layers and modules

[embedded content: layered architecture, four layers and one pure domain core]

The highlighted domain package is the only place business rules live; every other module either presents its results or stores them.

Modules are local Swift packages inside one repository. Dependencies point downward only; a lint step in CI fails the build on an upward import.

| Module | Responsibility | May import |
| --- | --- | --- |
| GarageDomain | Entities, event types, ledger rules, odometer and maintenance engine, fuel and cost calculators, validation | Foundation only |
| GarageData | Local store, outbox, file store, migrations, repositories implementing Domain protocols | GarageDomain |
| GarageSync | CKSyncEngine adapter, record mapping, conflict records | GarageDomain, GarageData |
| GarageVault | Key management, encryption, recovery, protected viewer support | GarageDomain |
| GarageDesign | Tokens, semantic colors, typography, component styles | SwiftUI |
| GarageMotion | Motion tokens, sequences, haptic and sound players | GarageDesign |
| GarageGraphics | Blueprint Line renderer, Studio-Lift pipeline, RealityKit showroom, share card renderer | GarageDomain, GarageDesign, GarageMotion |
| GarageFeatures (one target per tab) | Views and view models for Garage, Care, Drives, Insights, You, shared surfaces | All of the above except GarageSync internals |
| App, Widgets, Intents, Live Activities | Composition root, extensions, shared App Group data access | GarageFeatures, GarageData |

Extensions read through GarageData's read-only snapshot interface and never open the primary store for writes concurrently with the app (11.4).

### 11.3 State, concurrency and data flow

| Concern | Decision |
| --- | --- |
| View state | SwiftUI with the Observation framework; one view model per screen, owned by the view, annotated to the main actor |
| Data access | Repositories are async protocols; stores run on dedicated actors; no view touches the store directly |
| Flow | Unidirectional: view sends an intent to the view model, the model calls a use case in GarageDomain, the use case appends events, derived state updates, views observe the derived state |
| Cancellation | Long operations (import, rebuild, lifting, rendering) are cancellable tasks tied to the screen's lifetime |
| Time and randomness | Injected clock and identifier generator, so tests are deterministic |
| Errors | Typed domain errors mapped to user-facing messages in one place; no raw system error text shown |

### 11.4 Persistence, event ledger and derived state

Records the owner creates are stored as events in an append-only ledger; everything shown on screen is derived from them.

| Element | Specification |
| --- | --- |
| Event | Identifier (UUID), vehicle identifier, kind, versioned payload, occurred-at instant and zone, recorded-at instant, device identifier, optional superseded event identifier, previous hash, hash |
| Edits and deletes | An edit is a new event that supersedes the old one; a delete is a tombstone event; history stays inspectable (CA09, GA10) |
| Derived tables | Current records, task states, totals and the hero numeral are tables rebuilt incrementally on each event and fully rebuildable from the ledger; a rebuild is a supported recovery path (SH09) |
| Hash chain | Each device appends to its own per-vehicle chain: hash is SHA-256 over the previous hash and the canonical encoding of the event. This makes local tampering detectable by a verification pass; it is tamper-evident, not tamper-proof, because the device owner controls the store |
| Store | Default: SwiftData with CloudKit mirroring turned off, holding ledger and derived tables. Alternative kept open: SQLite through a thin in-house wrapper. The choice is made in the M01 spike on migration behavior, query performance with 50,000 events and concurrency with extensions (Assumption: SwiftData passes) |
| Files | Photos, attachments and route files live in the app container, referenced by identifier and checksum; the database never holds large blobs |
| App Group | A shared container holds a read-only snapshot for widgets and intents, written by the app after each change |
| Routes | One checksummed track file per drive plus an index row (10.7); the earlier plan to keep every sample as a database row is dropped |
| Migrations | Event payloads are versioned and upgraded on read; schema migrations are tested against archived fixture stores from every released version |

### 11.5 Sync design

iCloud sync is optional and off by default. Apple's SwiftData-with-CloudKit mirroring does not expose custom conflict resolution; this is reported in developer forum discussions I saw only as search snippets (Unverified in detail). Because the app needs a conflict screen (SH06) and an honest status (PR07), sync uses the lower-level engine instead.

| Aspect | Specification |
| --- | --- |
| Engine | CKSyncEngine, available from iOS 17, which manages scheduling and state while the app supplies record mapping and handles server-changed errors ([Apple documentation](https://developer.apple.com/documentation/cloudkit/cksyncengine-5sie5.md)) |
| Entitlements | iCloud with CloudKit and the Remote Notifications background mode, per that documentation |
| Database | The owner's private database, one custom zone for ledger records, assets as CKAsset |
| Why events help | Events are immutable, so the same event arriving twice is identical and merges trivially; true conflicts arise only when two devices supersede the same event differently |
| Conflict handling | Both superseding events are kept; the later recorded one is shown as current with a visible Other version flag; SH06 lets the owner choose; the choice is itself an event and the audit record is retained |
| Account changes | Sign-out, account switch and zone deletion are handled explicitly; data from one account is never merged into another (PR07) |
| Errors | Quota exceeded, network loss, throttling and partial failures surface as plain status with retry; local saves never wait on sync |
| Delete cloud data | PR17 removes the zone with progress and states what stays on device |
| Validation | A sync spike in M00 and the two-device suite E2E16 (16.3) must pass before sync is enabled for any release |

Sync is a hypothesis until the spike passes. If it does not, the launch ships local-only with export and import, and sync moves to the extended module list; the plan remains complete without it.

### 11.6 Shared design and motion packages

Tokens in 4.1 and motion tokens in 6.2 are defined once as code and used by the app, widgets and share renderers. A snapshot test records every token value so an accidental change fails CI.

### 11.7 Logging, diagnostics and observability

| Aspect | Specification |
| --- | --- |
| Logging | Unified logging with privacy-redacted fields; no coordinates, document text, VIN or amounts in logs |
| Crash and performance | System-provided metrics (MetricKit and the Xcode Organizer); no third-party SDK |
| Support logs | A redacted diagnostic bundle created only on the owner's request (PR14) |
| Opt-in telemetry | Minimal, local-first counters shown to the owner before any are sent; default off (2.6) |

### 11.8 Dependency policy

Launch uses Apple frameworks only. A dependency is added only with a written decision record covering purpose, alternatives, license, maintenance status, binary size, privacy manifest impact and removal cost. Required privacy manifests and required-reason API declarations are tracked in the release checklist (18.3).

### 11.9 Performance architecture

| Technique | Purpose |
| --- | --- |
| Derived snapshot for the Garage screen | First frame renders from one precomputed record, not a query storm |
| Background rebuild actor | Derived tables update off the main actor |
| Image downsampling and caches | Photos decoded at display size; memory warnings flush caches |
| Incremental chart data | Charts bind to pre-aggregated monthly buckets |
| Lazy 3D loading | RealityKit content loads on first showroom entry and unloads on exit |
| Budgets | Targets in 15.3, measured on reference devices in M01 and every milestone after |

### 11.10 Testing seams

Clock, identifier generator, location provider, notification center, file system, store, sync transport and entitlement provider are protocols with in-memory and fake implementations. Fakes are labeled as fakes in code and in test reports; passing a fake-backed test is never reported as device verification (16.1).

## 12. Security and privacy

The launch product has no GARAGE. server and no account, which removes most server-side risk and leaves device, file, share and sync risk. Security claims are limited to what is designed and tested; nothing here asserts absolute security.

### 12.1 Data inventory

| Data | Stored | Leaves the device | Protection | Delete path |
| --- | --- | --- | --- | --- |
| Vehicle details, records, costs | Local ledger and derived tables | Only through optional iCloud sync or an owner-initiated export | System file protection; app-switcher masking for sensitive screens | PR16, GA12 |
| Photos and attachments | App container files | Same as above | System file protection | Per item; PR16 |
| Vault documents and scans | Encrypted files in the container | Never through sync at launch; only by explicit export | Per-file encryption, Keychain master key, unlock gate (10.6) | VA06, PR16 |
| Recovery key | Shown once; owner keeps it | Never stored by the app in plain form | Wrapped copy only | Regenerate in PR21 |
| Location (drives, parking) | Track files and pins in the container | Only when the owner shares an export | Permission scoped to While Using; redaction before export | DR06, PR16 |
| Subscription state | System purchase data and a cached entitlement | Handled by the App Store | Verified transactions | Managed by the App Store |
| Diagnostics | Local logs, redacted | Only if the owner sends a bundle (PR14) | No sensitive fields logged | Auto-expire |
| iCloud data | The owner's private CloudKit database | To the owner's iCloud only; the developer cannot read it | Apple's account and transport protections | PR17 |

### 12.2 Threat model

| Threat | Scenario | Mitigation | Verification |
| --- | --- | --- | --- |
| Lost or unlocked device | Someone opens the app | Vault behind biometry or passcode; sensitive screens masked in the app switcher; lock on background after a short delay | UI test, manual lock tests |
| Backup or device restore | Vault files restored without the key | Master key is device-only; recovery key flow; honest limit text | Restore drill (16.5) |
| Malicious or malformed import | Crafted archive or CSV | Size and schema limits, no code execution, atomic commit, fuzz tests | Import fuzz suite |
| Share leak | Plate, VIN, home location or EXIF in an export | Redaction on by default, preview equals output, metadata stripping | Automated check of exported files |
| Deep link abuse | A crafted link opens a vault route or writes data | Single validating router; links never write without confirmation | Router tests |
| Lock screen exposure | Notification text reveals sensitive details | Reminder text avoids plates, amounts and document numbers; the lock-screen preview setting is respected | Copy review, manual test |
| Tampering | Edited local store to change history | Hash chain verification pass; Service Passport labels records as owner-reported (5.10) | Verification tests |
| Sync account change | Another iCloud account signs in | Explicit handling; no cross-account merge | E2E16 |
| Supply chain | Malicious dependency | No third-party runtime dependencies (11.8); signed builds only | Release checklist |
| Permission over-reach | Location or camera used beyond need | Just-in-time requests; denied states have full alternatives; no repeated prompts | Permission test matrix |
| Screen recording | Capture of vault documents | Not preventable in general; vault viewer hides content when the system reports capture where supported (Unverified) | Manual test |

### 12.3 Privacy design

1. **Minimize.** Collect only what a feature needs; location is never collected without a visible recording state.
2. **Local by default.** Nothing leaves the device without an owner action or an explicit iCloud choice.
3. **Explain before asking.** Every permission has a rationale screen (SH04) before the system prompt; denial always has an alternative.
4. **No tracking.** No advertising identifier, no cross-app tracking, no data broker, no third-party analytics SDK.
5. **Transparent control.** PR06 lists data held, permissions, sync and sharing in plain language and matches actual behavior.
6. **Retention.** Records are kept until the owner deletes them; diagnostics expire automatically; export and delete are always available.

App Store privacy details and the privacy manifest must match behavior exactly. With no server, no analytics and a private iCloud database, the expected declaration is minimal, but this is verified against the final build in M10 and not assumed (Unverified until then). Required-reason API usage is declared in the app's privacy manifest (18.3).

Legal context: you are in Sri Lanka and the audience may include other countries. Local data-protection law and regional rules such as those in the EU and UK may apply to an app distributed worldwide. I am not a lawyer; a qualified review of the privacy policy, terms and data practices is a release gate (21.3).

### 12.4 Security review gate

| Check | Requirement |
| --- | --- |
| Cryptography | CryptoKit and Keychain only; no custom primitives; key handling reviewed by someone other than the author |
| Storage | Verified that vault files are encrypted on disk, that no plaintext temp files remain after cancel or failure, and that thumbnails are protected |
| Standard mapping | Controls mapped to the OWASP Mobile Application Security Verification Standard; target level for storage and cryptography chosen in M01 (Assumption) |
| Static analysis | Compiler warnings as errors, SwiftLint or equivalent rules, and Xcode analysis clean |
| Fuzzing | Import, deep-link and archive parsers exercised with malformed input |
| Penetration review | A time-boxed manual review of vault, import and share paths before submission; scope and reviewer are an open item (21.3) |
| Incident response | A written plan for vulnerability reports, a contact address in PR13, and a patch process |

The gate result is recorded in the release evidence pack (18.5). A pass is evidence of reviewed controls, not proof of absence of vulnerabilities.

## 13. Screen registry

The registry holds 149 IDs: all 142 from v1.1 plus 7 new ones (OB12, GA13, CA23, CA24, PR21, SH11, EX17). Launch scope is 128 IDs; the other 21 (CA20 to CA22, DR14, EX01 to EX17) are conditional or extended and are not in launch builds. Counts check: 12 + 13 + 24 + 14 + 16 + 10 + 11 + 21 + 11 + 17 = 149.

The v1.1 per-screen contracts (layout, behavior, navigation and acceptance for each of the 142 original IDs, pages 9 to 18 of that document) remain the baseline and are not repeated here. This section lists every ID, its milestone and status, and records only what v2.0 changes or adds. Every row is also governed by the universal contract in section 14. A row marked Amended inherits its v1.1 contract plus the stated change; a row marked New carries its full contract below the tables.

Milestone numbers follow section 17.

### 13.1 Onboarding and first launch (OB, M03)

| ID | Screen | Status | v2.0 change |
| --- | --- | --- | --- |
| OB01 | Launch | Launch | Restore last route; no artificial delay |
| OB02 | Welcome | Launch | Shows the Blueprint Line drawing as the first image |
| OB03 | Personalization | Launch | Unchanged |
| OB04 | Add first vehicle | Launch, Amended | Body type chosen first; adds Explore the demo garage (OB12) |
| OB05 | Identification | Launch | Free-text plate and registration; VIN optional; regional identifiers not assumed standard |
| OB06 | Vehicle details | Launch | Odometer entered on the wheel with numeric alternative (5.3) |
| OB07 | Vehicle appearance | Launch, Amended | Blueprint Line is the default; Studio-Lift offered when a photo is added |
| OB08 | Maintenance setup | Launch | Templates by body and fuel type; unknown stays unknown |
| OB09 | Reminders setup | Launch | Shows how many reminders will be armed (10.8) |
| OB10 | iCloud setup | Launch | Sync described as optional; hidden if the sync spike fails (11.5) |
| OB11 | Garage reveal | Launch, Amended | First reveal sequence (5.6) |
| OB12 | Demo garage | Launch, New | Sample vehicle with labeled sample records; one tap to remove all sample data |

### 13.2 Garage and vehicles (GA, M03; showroom M08)

| ID | Screen | Status | v2.0 change |
| --- | --- | --- | --- |
| GA01 | Main garage | Launch, Amended | Hero numeral and gauge (5.4), vehicle switch (5.5), hero tiers (7.1) |
| GA02 | Vehicle collection | Launch | Unchanged |
| GA03 | Vehicle showroom | Launch, Amended | Three tiers with fallback chain; quality step-down label (7.5) |
| GA04 | Vehicle profile | Launch | Unchanged |
| GA05 | Edit vehicle | Launch | Unchanged |
| GA06 | Add vehicle | Launch | Unchanged |
| GA07 | Vehicle gallery | Launch | Unchanged |
| GA08 | Vehicle identity card | Launch, Amended | Share rules and metadata stripping (5.10, 8.4) |
| GA09 | Appearance editor | Launch, Amended | Tier selection and archetype color (7.1) |
| GA10 | Vehicle ownership history | Launch | Shows supersession history from the ledger |
| GA11 | Archive vehicle | Launch | Unchanged |
| GA12 | Delete vehicle | Launch | Unchanged |
| GA13 | Studio-Lift editor | Launch, New | Reposition, scale, retry and fallback (5.2) |

### 13.3 Care (CA, M04)

| ID | Screen | Status | v2.0 change |
| --- | --- | --- | --- |
| CA01 | Care overview | Launch, Amended | Status chips with labels; earliest-due rule (10.2) |
| CA02 | Mechanical anatomy | Launch, Amended | Rendered with Blueprint Line components; list alternative retained |
| CA03 | Component details | Launch | Unchanged |
| CA04 | Maintenance schedule | Launch | Binding limit shown per task (10.2) |
| CA05 | Add maintenance task | Launch | Unchanged |
| CA06 | Service timeline | Launch | Unchanged |
| CA07 | Service detail | Launch | Unchanged |
| CA08 | Add service | Launch, Amended | Service stamp on save (5.7) |
| CA09 | Edit service | Launch | Recalculation preview (10.2) |
| CA10 | Odometer history | Launch | Shows segments and estimate labels (10.2) |
| CA11 | Update odometer | Launch, Amended | Odometer Wheel with numeric alternative (5.3) |
| CA12 | Tire management | Launch | Unchanged |
| CA13 | Battery records | Launch | Unchanged |
| CA14 | Inspection checklist | Launch | Unchanged |
| CA15 | Workshop directory | Launch | Unchanged |
| CA16 | Workshop details | Launch | Unchanged |
| CA17 | Parts records | Launch | Unchanged |
| CA18 | Part detail | Launch | Unchanged |
| CA19 | Maintenance reminders | Launch, Amended | Window rules (10.8) |
| CA20 | Diagnostic dashboard | Conditional, M12 | Gated (8.6) |
| CA21 | Diagnostic details | Conditional, M12 | Gated (8.6) |
| CA22 | Adapter setup | Conditional, M12 | Gated (8.6) |
| CA23 | Odometer capture | Launch, New | Camera text recognition proposes a reading; owner confirms (8.2) |
| CA24 | Reminder schedule status | Launch, New | Armed versus queued reminders (10.8) |

### 13.4 Drives (DR, M07)

| ID | Screen | Status | v2.0 change |
| --- | --- | --- | --- |
| DR01 | Drive journal | Launch | Unchanged |
| DR02 | Recording setup | Launch | Unchanged |
| DR03 | Active drive | Launch, Amended | Live Activity where supported (8.5) |
| DR04 | Drive paused | Launch | Unchanged |
| DR05 | Drive summary | Launch | Gaps counted, never interpolated (10.7) |
| DR06 | Drive detail | Launch | Unchanged |
| DR07 | Cinematic replay | Launch, Amended | Route draw and Reduce Motion rules (5.8, 6.7) |
| DR08 | Drive editor | Launch | Unchanged |
| DR09 | Manual trip entry | Launch | Unchanged |
| DR10 | Drive gallery | Launch | Unchanged |
| DR11 | Parking | Launch | Unchanged |
| DR12 | Share journey | Launch | Home radius and trimming (10.7) |
| DR13 | Saved routes | Launch | Unchanged |
| DR14 | Route discovery | Extended, M12 | Gated |

### 13.5 Insights (IN, M05)

| ID | Screen | Status | v2.0 change |
| --- | --- | --- | --- |
| IN01 | Insights overview | Launch, Amended | Period total as the hero numeral with completeness |
| IN02 | Expense list | Launch | Unchanged |
| IN03 | Add expense | Launch | Receipt scan proposal (8.2) |
| IN04 | Expense detail | Launch | Unchanged |
| IN05 | Edit expense | Launch | Unchanged |
| IN06 | Fuel log | Launch | Unchanged |
| IN07 | Add fuel record | Launch, Amended | Repeat last and odometer wheel (8.2) |
| IN08 | EV charging log | Launch | Unchanged |
| IN09 | Add charging record | Launch | Unchanged |
| IN10 | Cost analysis | Launch | Per-currency totals (10.3) |
| IN11 | Efficiency analysis | Launch | Formulas in 10.4 |
| IN12 | Vehicle comparison | Launch | Unchanged |
| IN13 | Budget settings | Launch | Unchanged |
| IN14 | Ownership report | Launch | Free export |
| IN15 | Monthly recap | Launch | Recap card rules (5.9) |
| IN16 | Annual recap | Launch, Amended | Year in the Garage (5.9) |

### 13.6 Vault (VA, M06)

| ID | Screen | Status | v2.0 change |
| --- | --- | --- | --- |
| VA01 | Vehicle vault | Launch, Amended | Recovery key status notice (10.6) |
| VA02 | Add document | Launch | Unchanged |
| VA03 | Scanner | Launch | Unchanged |
| VA04 | Scan review | Launch | Unchanged |
| VA05 | Extracted information | Launch | Proposals only, never auto-saved (8.2) |
| VA06 | Document detail | Launch | Unchanged |
| VA07 | Document editor | Launch | Unchanged |
| VA08 | Secure unlock | Launch | Recovery path (10.6) |
| VA09 | Export documents | Launch | Unchanged |
| VA10 | Expiration overview | Launch | Unchanged |

### 13.7 Studio (ST, M08)

| ID | Screen | Status | v2.0 change |
| --- | --- | --- | --- |
| ST01 | Studio showroom | Launch | Archetype models and environments (7.2, 7.6) |
| ST02 | Paint and wrap | Launch | Body-color parameter on `Body_Paint` (7.3) |
| ST03 | Wheels | Launch | Archetype variants only; fitment disclaimer retained |
| ST04 | Exterior | Launch | Unchanged |
| ST05 | Interior | Launch | Unchanged |
| ST06 | Before and after | Launch | Unchanged |
| ST07 | Saved builds | Launch | Unchanged |
| ST08 | Build detail | Launch | Unchanged |
| ST09 | Modification wishlist | Launch | Unchanged |
| ST10 | Actual modifications | Launch | Unchanged |
| ST11 | Unsupported model | Launch | Points to Blueprint Line and Studio-Lift tiers |

### 13.8 You: profile, settings, Pro (PR, M09 and M10)

| ID | Screen | Status | v2.0 change |
| --- | --- | --- | --- |
| PR01 | Profile | Launch | Plan and sync state in plain words |
| PR02 | Edit profile | Launch | Unchanged |
| PR03 | Appearance | Launch | Light, dark, system with contrast rules (4.2) |
| PR04 | Units and currency | Launch | Rules in 10.3 |
| PR05 | Notification settings | Launch | Unchanged |
| PR06 | Privacy center | Launch | Matches 12.1 |
| PR07 | Sync status | Launch | Honest states (11.5) |
| PR08 | Backup and export | Launch | Free formats (10.10) |
| PR09 | Security settings | Launch, Amended | Recovery key and honest limits (10.6) |
| PR10 | Subscription | Launch | Rules in 10.9 |
| PR11 | Premium paywall | Launch | Rules in 10.9 |
| PR12 | Purchase recovery | Launch | Unchanged |
| PR13 | Help center | Launch | Security contact (12.4) |
| PR14 | Contact support | Launch | Unchanged |
| PR15 | Legal | Launch | Unchanged |
| PR16 | Reset local data | Launch | Unchanged |
| PR17 | Delete cloud data | Launch | Unchanged |
| PR18 | About | Launch | Unchanged |
| PR19 | Accessibility preferences | Launch, Amended | Motion, haptics and sound switches (6.3, 6.4, 6.7) |
| PR20 | Data import | Launch | Dry-run report (10.10) |
| PR21 | Vault recovery key | Launch, New | Create, verify and regenerate the recovery key (10.6) |

### 13.9 Shared surfaces (SH, M02 to M10)

| ID | Screen | Status | v2.0 change |
| --- | --- | --- | --- |
| SH01 | Global search | Launch | Vault content never searched |
| SH02 | Quick-add sheet | Launch, Amended | Odometer first, last-used defaults (8.2) |
| SH03 | Notification center | Launch | Evidence-based states (10.8) |
| SH04 | Permission explanation | Launch | Unchanged |
| SH05 | Offline status | Launch | Unchanged |
| SH06 | Sync conflict resolution | Launch, Amended | Both versions kept; choice recorded as an event (11.5) |
| SH07 | File import | Launch | Unchanged |
| SH08 | Export preview | Launch | Unchanged |
| SH09 | Recovery screen | Launch, Amended | Offers ledger rebuild (11.4) |
| SH10 | Update information | Launch | Unchanged |
| SH11 | Service Passport | Launch, New | Builder, preview and export of selected records (5.10) |

### 13.10 Extended ecosystem (EX, M12)

| ID | Screen | Status | v2.0 change |
| --- | --- | --- | --- |
| EX01 | Community feed | Extended | Gated (8.6) |
| EX02 | Public garage | Extended | Gated |
| EX03 | Create post | Extended | Gated |
| EX04 | Post detail | Extended | Gated |
| EX05 | Clubs | Extended | Gated |
| EX06 | Events | Extended | Gated |
| EX07 | Parts discovery | Extended | Gated |
| EX08 | Compatibility details | Extended | Gated |
| EX09 | Supplier quotation | Extended | Gated |
| EX10 | Workshop discovery | Extended | Gated |
| EX11 | Workshop booking | Extended | Gated |
| EX12 | Transfer ownership | Extended | Verified recipient transfer; the launch Service Passport is SH11 |
| EX13 | Account creation | Extended | Gated |
| EX14 | Account security | Extended | Gated |
| EX15 | Account deletion | Extended | Gated |
| EX16 | Reporting and moderation | Extended | Gated |
| EX17 | Apple Watch companion | Extended, New | Separate target; glance and quick log; gated (8.5) |

### 13.11 Contracts for the seven new screens

| ID | Purpose and layout | Actions and navigation | States and acceptance |
| --- | --- | --- | --- |
| OB12 Demo garage | Sample vehicle with sample records, every record labeled Sample; the same Garage layout as GA01 | Explore, Add my own vehicle, Remove sample data; reached from OB04 and from You | Sample records never mix with real totals; removal is one confirmation; works with no permissions |
| GA13 Studio-Lift editor | Lifted subject on the studio plane with drag and pinch, retry and use-original controls | Save, Cancel, Retry, Use original photo; reached from OB07, GA07, GA09 | States: processing, success, poor mask, failed; failure always reaches the original-photo fallback; Cancel keeps the previous hero |
| CA23 Odometer capture | Camera view with a framing guide and a proposed reading chip | Use this reading, Retake, Enter by hand; opens CA11 pre-filled on confirm | Permission denied shows Enter by hand; proposal is never saved without confirmation |
| CA24 Reminder schedule status | Two lists: Armed and Queued, each with the expected scheduling date and vehicle | Open item, Reschedule, Disable; reached from CA19 and SH03 | Counts equal the actual pending requests; no delivery claims |
| PR21 Vault recovery key | Key display in grouped characters and QR, with a confirmation step | Copy, Save to Files, Print, Confirm saved, Regenerate | Regenerating re-wraps the master key and invalidates the old key after confirmation; reauthentication required |
| SH11 Service Passport | Record picker, redaction toggles, preview of the export | Export as PDF or archive, Share, Cancel | Preview equals output; records labeled owner-reported unless a document is attached; plate and VIN masked by default |
| EX17 Apple Watch companion | Next due item and a quick-log control | Log fuel or service, Open on phone | Extended gate; no launch dependency |

## 14. Universal screen contract

Every screen in section 13 is specified, built and accepted against the same contract. A screen is not done until each field has an answer and each applicable state has been seen working. This section replaces the shorter universal states list in v1.1 section 31 and keeps all of its intent.

### 14.1 Contract fields

| Field | Required content |
| --- | --- |
| Purpose | One sentence: what the owner accomplishes here |
| Entry and exit | Every way in (tab, push, sheet, deep link, notification, widget, intent) and every way out |
| Data | Source repositories, derived values used, freshness rule, who writes |
| Layout | Regions top to bottom, spacing tokens, adaptive rules for each width class |
| Assets | Photos, drawings, glyphs, sounds, models, with provenance entries (7.8) |
| Components | Components from 4.7 with variants used |
| Gestures and input | All gestures, their conflicts and cancellations, keyboard and Switch Control equivalents |
| Motion and haptics | Named tokens and sequences used (section 6) with Reduce Motion behavior |
| States | The states in 14.2 that apply, each with its content |
| Accessibility | Reading order, labels and values, actions, Dynamic Type behavior, contrast pairs |
| Performance | Measured budget and the measurement method |
| Failure handling | What happens on each failure and what is preserved |
| Privacy and security | Data shown, masking, lock behavior, permission use |
| Acceptance | Measurable pass conditions, linked to test identifiers |

### 14.2 State coverage matrix

Each screen marks every state Required, Not applicable (with a reason) or Deferred (with the milestone).

| State | Definition | Rule |
| --- | --- | --- |
| Loading | Data is being prepared | Appears only after 100 ms; skeleton matches final layout; never a blocking spinner for local data |
| Empty | No data exists yet | Explains the value in one line and offers one real action |
| Partial | Some data present or some unknown | Unknown shown as unknown; completeness stated |
| Populated | Normal | Reference layout |
| Error | An operation failed | States what failed, what was preserved, and a recovery action; no raw error codes |
| Offline | No network | Local work continues; sync shown as queued, never as an error screen (SH05) |
| Permission denied or limited | The system denied access | Explains the alternative and links to Settings; no repeated prompts (SH04) |
| Locked | Vault or protected content | Content hidden; unlock action; deep links held until success |
| Restoring | After relaunch or interruption | Previous position and draft restored |
| Stale | Derived data may be outdated | Labeled with its age; refreshes on open |
| Conflict | Two versions exist | SH06 path with both versions retained |
| Destructive pending | A destructive action awaits confirmation | Named consequences; Cancel is the default |
| Read-only | Archived or entitlement limited | Explains why and how to change it |

Cross-cutting variants every screen must pass: light, dark and increased contrast; Reduce Motion, Reduce Transparency; Dynamic Type from the smallest to the largest accessibility size; VoiceOver, Switch Control and Full Keyboard Access; long names and long numbers; right-to-left layout is checked as a readiness item though Arabic and Hebrew are not launch languages (15.2).

### 14.3 Viewport and device matrix

Reference widths are 375, 390, 402, 430 and 440 pt in portrait (Assumption: the exact device list is confirmed in M01). Landscape is supported only for showroom, replay and media viewers; other screens lock to portrait on iPhone and adapt on larger or foldable sizes through size-class-driven layout (4.4). No layout depends on a fixed device size or a notch, and every control remains reachable at the largest Dynamic Type size.

### 14.4 Definition of done for a screen

1. The contract in 14.1 is complete and reviewed.
2. Every required state is reachable in a debug fixture and has a snapshot test.
3. The accessibility audit passes with VoiceOver on device (16.4).
4. The performance budget is measured on the reference devices and recorded.
5. Reduce Motion, haptics-off and sound-off paths are exercised.
6. No placeholder, fixture or simulated data is reachable in a release build, and no control is a dead end.
7. The screen's rows in the traceability matrix (19) are set to Implemented, then Verified only after the stated verification ran.

### 14.5 Worked contract: GA01 Main garage

| Field | Specification |
| --- | --- |
| Purpose | See the active vehicle and what needs attention next, and start the most common actions |
| Entry and exit | Entry: app launch, tab selection, widget tap, notification, vehicle picker. Exit: hero to GA03; numeral and item name to the Care detail for that task; quick-add to SH02; picker to GA02; search to SH01 |
| Data | Single derived snapshot per vehicle: name, hero asset reference and tier, latest or estimated odometer with its label, hero item (10.2), counts of overdue and due soon, last three records |
| Layout, top to bottom | Navigation bar with vehicle picker and search; hero region (height 44 percent of the safe area, between 280 and 420 pt); hero numeral with unit and item name; gauge; status chips for overdue and due soon with text labels; two facts row (odometer, last service); Recent list of the last three records; floating quick-add; system tab bar |
| Adaptive | At accessibility Dynamic Type sizes the hero shrinks to a minimum of 200 pt, the numeral takes its own line, the gauge becomes a bar, and facts stack; on wider sizes the hero and facts sit side by side |
| Gestures | Horizontal swipe on the hero switches vehicle (5.5); tap hero opens GA03; no custom vertical gesture on the page; Switch Control and VoiceOver reach the picker through the navigation bar |
| Motion | Draw-on on first appearance only; numeral Ratchet on value change; vehicle switch sequence (6.5); all with Reduce Motion substitutes |
| States | Loading (first frame from snapshot; hero placeholder in the vehicle's body-type drawing); Empty (no vehicles: OB04 route); Partial (no tasks: odometer and Add first task); Populated; Stale (widget-sourced data older than 24 hours shows its age); Error (store unavailable: SH09); Locked not applicable; Read-only (archived vehicle shows an Archived label and Restore action) |
| Accessibility | Reading order: picker, vehicle name, hero description, numeral with unit and item, status chips, facts, recent records, quick-add; custom actions for Switch vehicle and Quick add; gauge decorative; all pairs from 4.2 |
| Performance | v1.1 budgets retained: cold launch p95 at most 1.5 s and warm launch p95 at most 0.5 s to a usable local interface; the first frame uses only the snapshot; hero loading is deferred and never blocks the numeral |
| Failure handling | A failed hero asset load falls back along the chain in 7.1; a failed snapshot rebuilds from the ledger; the screen never shows a blank hero |
| Privacy | Plate and VIN are not shown on this screen; widgets show the nickname only |
| Acceptance | The numeral equals the earliest-due calculation on the 12 reference fixtures (10.2); 30 seconds of rapid vehicle switching leaves no stale value; all states in the fixture catalog render without clipping from the smallest to the largest Dynamic Type size; VoiceOver script passes (16.4); v1.1 test references E2E01, E2E02 and E2E18 pass |

## 15. Accessibility, localization and performance

These three areas are specified together because each constrains the signature experiences. Targets are conformance goals to be verified; none is claimed as met.

### 15.1 Accessibility

The target is parity: every task completable with VoiceOver, Voice Control, Switch Control and Full Keyboard Access, at every Dynamic Type size, with the same information as the visual experience. The reference standard is WCAG 2.2 level AA applied to native patterns, plus Apple's accessibility guidance.

| Feature | Specification |
| --- | --- |
| VoiceOver | Every control has a label, value and trait; reading order follows 14.5; decorative drawings are hidden; the Blueprint Line is one element with a description and reachable components by rotor; async results are announced |
| Voice Control and Switch Control | All controls have discoverable names; no gesture-only action; every gesture has a button or custom action equivalent |
| Full Keyboard Access | Logical focus order, visible focus, no keyboard traps, sheet dismissal by Escape |
| Dynamic Type | All text uses text styles; layouts reflow at accessibility sizes (14.3); no truncation of numbers or status text |
| Bold Text | Respected throughout; hero numeral weight does not clip |
| Increased Contrast | Dedicated token variants (4.1); hairlines strengthen |
| Differentiate Without Color | Every status has a text label and an icon shape (3.4) |
| Reduce Motion and Reduce Transparency | Behavior in 6.7 and 4.5 |
| Touch targets | At least 44 by 44 pt; spacing prevents accidental activation of destructive controls |
| Charts | Each chart has an accessible description and a data table alternative; audio graph support through the charts framework's accessibility descriptor where available (Unverified for the chosen chart types) |
| Maps and replay | A textual timeline (time, distance, events) is the equivalent of the visual route |
| 3D and showroom | A description of the vehicle and its current variant; three still angles available; no interaction requires manipulation |
| Odometer Wheel | Adjustable trait with increments of 1, 10 and 100, plus numeric field default under assistive technology (5.3) |
| Forms | Visible labels, inline errors announced, error summary on submit, correct keyboard types and content types |
| Time limits | None; no auto-dismissing content that carries information |
| Cognitive load | One primary action per screen; plain language; destructive actions named; consistent placement |

App Store accessibility labels, where Apple offers them in App Store Connect, are declared only for features verified on the release build (18.4; the current form of those declarations is Unverified until I check App Store Connect).

### 15.2 Localization

| Aspect | Specification |
| --- | --- |
| Launch language | English, with region formats for Sri Lanka, United Kingdom and United States |
| Planned | Sinhala and Tamil after launch, chosen for Sri Lankan owners; Japanese is evaluated for the Japanese-import market (Assumption) |
| Mechanism | String catalogs from day one; every user-visible string externalized; no string concatenation; plural and gender-neutral wording; comments for translators |
| Formatting | Dates, numbers, currencies, units and sorting use system formatters; Sri Lankan rupee formatting verified |
| Expansion | Layouts tolerate at least 40 percent text growth; pseudolocalization runs in CI |
| Right-to-left | Layouts are mirrored by construction and checked in a pseudo right-to-left run; not a launch language |
| Sinhala and Tamil scripts | Line height, font fallback and truncation reviewed with a native reader before release; tabular figures may differ; digits stay Western by default with a setting |
| Identifiers | Registration and chassis numbers are free text with optional pattern hints per region; no assumption of a standard VIN (2.1) |

### 15.3 Performance budgets

Budgets are measured on release builds on physical devices. Reference devices are an iPhone 11 class phone, a mid-range recent phone and the newest phone; which devices you own is not verified and is an open item (21.3). Rows marked v1.1 are retained from the original plan; the rest are new Assumptions to be replaced by measurements in M01.

| Metric | Target | Source |
| --- | --- | --- |
| Cold launch to usable local interface | p95 at most 1.5 s | v1.1 |
| Warm launch to usable state | p95 at most 0.5 s | v1.1 |
| Garage first frame from snapshot | Under 100 ms after route restore | Assumption |
| Scrolling and transitions | No sustained hitch; hitch ratio threshold set from baseline | Assumption |
| Signature sequences | Meet 6.8 | Assumption |
| Query on a 50,000-event ledger | p95 under 50 ms for a derived read; rebuild of one vehicle under 5 s | Assumption |
| Memory, typical screens | Under 200 MB resident; showroom per 7.5 | Assumption |
| Energy, drive recording | A 60-minute recording uses no more than 6 percent of the battery on the reference device | Assumption |
| Install size | Under 150 MB download with six archetype models | Assumption |
| Widget refresh | Snapshot read under 50 ms; no network | Assumption |
| Import of a 10,000-record archive | Completes with progress in under 30 s and remains cancellable | Assumption |

### 15.4 Measurement methods

| Method | Use |
| --- | --- |
| Instruments | Time Profiler, Animation Hitches, Allocations, Leaks, Energy Log, Core Animation |
| XCTest metrics | Launch, signposted intervals, memory and CPU in repeatable performance tests with baselines |
| Signposts | Placed around launch, snapshot build, hero load, rebuild and import |
| Field data | System-provided metrics through MetricKit and the Xcode Organizer after release |
| Thermal and battery | Fixed scripted sessions on devices, recorded with device model, OS build and temperature state |

Each milestone exit records the measured values against these budgets. An unmet budget is reported as unmet in the readiness assessment (22) rather than waived.

## 16. Quality assurance and testing

Testing is organized around what each kind of evidence can prove. A test result is always reported with its evidence class, so a passing test on a fake or a simulator is never presented as device verification.

### 16.1 Evidence classes

| Class | Meaning | Can support |
| --- | --- | --- |
| F: fixture | Deterministic unit or integration test on fakes | Rules, calculations, state machines |
| S: simulator | Automated or manual run in the simulator | Layout, navigation, flows without hardware behavior |
| D: device | Run on a physical device in a release build | Haptics, frame pacing, battery, camera, location, thermal, memory, true launch time |
| R: review | Human inspection against a written criterion | Visual quality, copy, accessibility judgment, motion feel |
| B: beta | Observed with real owners on TestFlight | Usability, reliability in the wild |

A requirement marked Verified in 19 must name the class and the artifact (report, recording or build). Class F and S evidence alone never marks a motion, haptic, performance or battery requirement as Verified.

### 16.2 Domain test suite (class F)

| Area | Cases |
| --- | --- |
| Odometer | Normal increment, lower reading blocked, correction, replacement segment totals, kilometers and miles round trip at 1.609344, estimate labeling |
| Earliest-due rule | 12 fixtures: single limits, dual limits, overdue ordering, ties, deferred, not applicable, unknown, no eligible task, time-only, distance-only |
| Task completion and edit | Next baseline, edit of a past completion with recalculation preview and cancel, delete tombstone |
| Fuel and energy | Full-to-full, partial fills, missed fill gap, first fill baseline, EV session, division by zero, mixed units |
| Costs and currency | Decimal arithmetic, per-currency totals, rate-supplied combined total, rounding at display only |
| Dates | Time zone change, daylight-saving transitions, due date end-of-day rule, leap day |
| Ledger | Append, supersede, tombstone, rebuild equals incremental, hash-chain verify and tamper detection |
| Notification window | More than the budget of pending reminders, per-vehicle fairness, reconcile after edits, stale removal |
| Import and export | Round trip equality, dry-run counts, malformed files, size limit, atomic rollback |
| Router | Ownership validation, vault lock holding, malformed parameters |

Coverage goal for GarageDomain: at least 90 percent of lines and every rule in section 10 mapped to at least one case (Assumption). Coverage is a signal, not a proof.

### 16.3 End-to-end suite

The v1.1 appendix scenarios E2E01 to E2E20 are retained with their original definitions, including E2E16 (two-device sync). The following are added.

| ID | Scenario | Class |
| --- | --- | --- |
| E2E21 | First reveal and demo garage: first launch to saved vehicle with one task; sample data removal | S, D, B |
| E2E22 | Odometer Wheel entry, rollover and numeric alternative under VoiceOver | D |
| E2E23 | Studio-Lift on the 40-photo set, including failures reaching the fallback | D, R |
| E2E24 | More than 40 reminders across three vehicles; armed and queued lists match pending requests | F, D |
| E2E25 | Vault recovery drill: create key, add documents, restore to a second device, unlock with the recovery key, lose-key warning | D |
| E2E26 | Service Passport and share cards: preview equals output, plate and VIN masked, metadata absent | F, D |
| E2E27 | Motion interruption at 25, 50 and 75 percent for each signature sequence | S, D |
| E2E28 | Purchase, renewal, expiry, restore, offline entitlement and downgrade using a StoreKit test session, then TestFlight sandbox | F, D |
| E2E29 | Process kill during save, import and recording; recovery without partial records | D |
| E2E30 | Low storage during photo save and export; clear error, nothing lost | D |

### 16.4 Accessibility testing

| Test | Method |
| --- | --- |
| Automated audit | Accessibility inspection run over every screen in the fixture catalog, results triaged |
| VoiceOver scripts | Written scripts for the six journeys in 9.6, executed on device by someone other than the implementer |
| Dynamic Type sweep | Every screen at the smallest, default and largest accessibility sizes; screenshots reviewed |
| Contrast check | Token pairs from 4.2 asserted in CI; text over photography measured on the worst-case image set |
| Switch Control and Voice Control | Manual pass over the main journeys |
| Motion and haptics parity | Reduce Motion on, haptics off, sound off runs of every signature experience |
| Assisted user review | At least two people who use assistive technology daily review the prototype before submission; recruiting them is an open item (21.3) |

### 16.5 Reliability and failure testing

Scripted device sessions cover airplane mode, low-power mode, thermal pressure, denied and revoked permissions mid-flow, iCloud sign-out, time-zone and clock changes, locale changes, restore from backup, interrupted launches, store corruption leading to SH09, and a full restore drill for the vault. Each records the outcome and what the owner would see.

### 16.6 Visual regression and review

Snapshot tests capture each state in 14.2 for every launch screen across light, dark, increased contrast and two Dynamic Type sizes, and a golden-image set for every Blueprint Line body type. A snapshot library may be added as a test-only dependency after a decision record (11.8). Snapshots catch change, not quality: design review (class R) against section 3 and 5 criteria is a separate gate.

### 16.7 Beta program

| Stage | Scope | Exit |
| --- | --- | --- |
| Internal | You and any helpers on device builds | No Severity 1 or 2 open |
| Prototype test | Five owners on the Hero Slice (17.2) | Findings recorded; changes decided in writing |
| TestFlight external | A cohort sized by what you can support, including Sri Lankan and Japanese-import owners | Crash-free sessions and data-integrity reports reviewed; usability findings triaged |

No beta size, retention or crash-free percentage is promised in this plan.

### 16.8 Severity and exit criteria

| Severity | Definition | Release rule |
| --- | --- | --- |
| 1 | Data loss or corruption, security or privacy exposure, crash on launch, wrong due-date or numeral shown as true | Must be fixed and re-verified |
| 2 | A core journey blocked or materially degraded, accessibility blocker, budget missed by a wide margin | Must be fixed, or the feature is withdrawn from the release |
| 3 | Visible defect with workaround | Fix or document before release if it affects a signature experience |
| 4 | Minor polish | Backlog |

### 16.9 Limits of testing

Tests cannot prove the absence of defects, cannot judge whether a motion feels right, and cannot substitute for real owners using real cars over months. Subjective quality (feel, delight, originality) is assessed by structured review and owner tests, and reported as findings, not as scores.

## 17. Roadmap

The roadmap fixes the three biggest risks in v1.1: it designed all 142 screens in M01 before any native motion existed, it carried an optimistic estimate, and it treated sync and 3D as given. The new order proves feel and feasibility first, then builds breadth.

### 17.1 Delivery principles

1. **Spikes before commitments.** Anything that could change scope (sync, 3D export, notification limits, intelligence availability) is tested in M00 and M01.
2. **One vertical slice first.** The Hero Slice (17.2) is built natively on a device before the other screens are designed in detail.
3. **Design in tiers** (17.4), so depth of design effort matches the screen's importance.
4. **Evidence pack at every milestone.** Each exit records builds, test results by evidence class (16.1), measurements against 15.3 and open defects.
5. **No half-features.** A module is either complete to its contract or not shipped (8.6).

### 17.2 M00 and M01 in detail

**M00 Validation and spikes.** Each spike has a pass condition and a fallback decision made in advance.

| Spike | Pass condition | Fallback if it fails |
| --- | --- | --- |
| Store choice | SwiftData holds a 50,000-event ledger with acceptable query time, migrations and extension access (11.4) | SQLite wrapper |
| CKSyncEngine two-device sync | Two physical devices converge after offline edits, account change and zone reset (11.5) | Ship local-only; sync becomes extended |
| Blender to USDZ round trip | One archetype blockout exported, validated and rendered on an iPhone 11 class device within budget (7.4) | Apple USD conversion path, then glTF conversion |
| Vision subject lifting | Acceptable result on at least 30 of 40 test photos (Assumption) with clean failure handling | Studio-Lift becomes an owner-adjusted crop; Blueprint Line remains the hero |
| Notification limits | The pending limit and the 40-item window behave as designed (10.8) | Reduce the budget |
| Live Activity and widget limits | Behavior matches 8.5 | Narrow the feature |
| On-device model availability | Probe availability and cost on target devices (8.3) | Drop natural-language entry |
| Owner interviews and competitor teardown | 8 to 12 interviews, six teardowns (2.6) | None; required |

**M01 Hero Slice and design system.** The slice is a native build on a physical device with fixture data containing: GA01 with the Blueprint Line for two body types, the hero numeral and gauge, the vehicle switch, the Odometer Wheel in CA11, the service stamp in CA08, authored haptics, Reduce Motion paths, light and dark tokens, and the motion package. It is tested with five owners (16.7). Exit: owner findings recorded, motion timings frozen or revised, performance measured, design system version 1 published, tiered design plan approved.

### 17.3 Milestones and effort

Effort is in person-weeks of full-time work for one developer including design, testing and fixes (Estimate). It replaces the v1.1 range of 31 to 56 person-weeks because of the added Hero Slice, spikes, Blender archetypes, vault recovery, reminder window, odometer capture, Service Passport and test scope. Extended modules (M12) are excluded and estimated per gate.

| Milestone | Scope | Exit evidence | Low | High |
| --- | --- | --- | --- | --- |
| M00 Validation and spikes | Section 17.2 spikes, interviews, teardown, accounts and approvals checklist | Spike report, decisions recorded | 3 | 5 |
| M01 Hero Slice and design system | 17.2 slice, tokens, motion package, tiered design plan | Gate 1 review, five-owner test, measurements | 5 | 8 |
| M02 Foundation | Domain package, store, ledger, navigation shell, router, shared surfaces SH01 to SH05, SH07 to SH10, privacy manifest | Domain suite green, fixture catalog | 4 | 7 |
| M03 Onboarding and garage | OB01 to OB12, GA01, GA02, GA04 to GA13 | E2E01, E2E21 | 4 | 7 |
| M04 Care | CA01 to CA19, CA23, CA24 | E2E03, E2E24, earliest-due fixtures | 5 | 9 |
| M05 Insights | IN01 to IN16 | E2E07, formula fixtures | 3 | 6 |
| M06 Vault | VA01 to VA10, PR21 | E2E09, E2E25 | 4 | 7 |
| M07 Drives | DR01 to DR13 | Device recording and battery measurement | 4 | 7 |
| M08 Studio and 3D | GA03 tiers, ST01 to ST11, six archetypes, share cards | E2E11, E2E23, render budgets | 6 | 10 |
| M09 Pro, widgets, intents, intelligence | PR10 to PR12, widgets, intents, Live Activity, SH11, optional on-device features | E2E28 | 4 | 6 |
| M10 Hardening and sync | Accessibility, performance, security review, SH06, PR07 sync if the spike passed, remaining PR and SH screens | Gate 3 evidence pack | 4 | 8 |
| M11 Release | Store assets, portfolio README and recordings from real builds, privacy and policy review, submission, staged rollout | Gate 4 release gates (18.5) | 1 | 2 |
| Total |  |  | 47 | 82 |

Totals check: lows 3 + 5 + 4 + 4 + 5 + 3 + 4 + 4 + 6 + 4 + 4 + 1 = 47; highs 5 + 8 + 7 + 7 + 9 + 6 + 7 + 7 + 10 + 6 + 8 + 2 = 82. Phase subtotals in the diagram: Validate 8 to 13, Core 16 to 29, Depth 14 to 24, Complete 9 to 16.

What the figure means: at 40 hours a week this is roughly 11 to 19 months; at an illustrative 15 hours a week it is about 29 to 51 months. Elapsed time depends entirely on your available hours, which are not known to me. The estimate has no historical velocity behind it and should be revised after M01 using measured throughput.

[embedded content: roadmap, four phases, four gates and a parallel assets track]

Gates: Gate 1 is the Hero Slice review and spike results (end of M01). Gate 2 is core modules working on device (end of M05). Gate 3 is feature complete with the evidence pack (end of M10). Gate 4 is the release decision (18.5).

### 17.4 Tiered design plan

v1.1 required exact design for every screen in M01. That is replaced by three tiers so design effort goes where it changes the product.

| Tier | Screens | Design depth | When |
| --- | --- | --- | --- |
| A: signature | GA01, GA03, GA13, CA08, CA11, CA23, OB02, OB11, OB12, DR07, IN16, SH11 | Pixel-level comps, motion prototype and device test | M01 and refined before each milestone |
| B: core | About 40 screens that carry daily use: forms, lists, details, charts, vault | Component-level spec from the design system, one reviewed comp per pattern | Before the milestone that builds them |
| C: pattern | Remaining launch screens | Built from patterns and the contract in 14.1; reviewed in the build | During the milestone |

Every screen still meets 14.4. The tier controls how early and how deeply it is drawn, not whether it is complete.

### 17.5 Dependencies and critical path

The critical path is M00, M01, M02, then M03 to M05, with M06 to M08 able to run in any order after M02 once their spikes pass. The assets track (Blender archetypes, environments, sounds, glyphs) runs in parallel from the end of M01 and must finish before M08 exits. External dependencies and approvals are tracked in 21.3, notably Apple Developer Program membership, App Store review, entitlements for iCloud and any later CarPlay, and legal review of policies.

## 18. CI/CD, App Store readiness and maintenance

This section turns the plan into a repeatable build and release process. Nothing here is executed yet; accounts, certificates and App Store Connect records are open items (21.3).

### 18.1 Repository and continuous integration

| Element | Specification |
| --- | --- |
| Repositories | App repository (packages, app, extensions, tests) and a separate assets repository for Blender sources, textures and the manifest (7.3) |
| Branching | Trunk-based with short-lived branches; protected main; every change by pull request |
| Authorship | Commits are authored by you only; no assistant is added as contributor or co-author |
| CI service | Xcode Cloud, GitHub Actions on macOS runners, or a local script; the choice is made in M00 on cost and Xcode 27.1 availability on the runner (Unverified) |
| On every pull request | Build for iOS 26.0 and the current SDK, unit and fixture tests, token contrast test, module import lint, static analysis, string catalog check, pseudolocalization build, privacy manifest check |
| Nightly | Full UI test run on simulators, snapshot tests, asset manifest check, USD validation of every model, performance tests on available devices |
| Release candidate | Archive, symbol upload, size report, dependency and license report, evidence pack assembly (18.5) |
| Secrets | None in the repository; signing assets in the Keychain or the CI secret store; no credentials in logs |
| Reproducibility | Pinned Xcode version, locked Swift package versions (none at launch), recorded build number and commit |

### 18.2 Environments and configuration

| Environment | Purpose | Notes |
| --- | --- | --- |
| Debug fixtures | Development with fixture catalogs | Fixtures live only in debug and test targets; a build check fails a release if fixture code is linked |
| StoreKit test | Local subscription testing | Configuration file in the repository |
| CloudKit development | Sync spike and tests | Production schema deployed only after the spike and a schema review |
| TestFlight | Internal and external beta | Sandbox purchases |
| Production | App Store | Staged rollout |

### 18.3 App Store submission requirements

I have not checked the current App Store Review Guidelines or App Store Connect requirements for 2026 line by line; this list is the working checklist to be verified against Apple's current pages in M11.

| Item | Requirement |
| --- | --- |
| Program | Apple Developer Program membership active (21.3) |
| App record | Name availability, bundle identifier, capabilities and entitlements (iCloud, background modes, App Groups, Push for Live Activity updates if used) |
| Privacy | Privacy policy URL, App Privacy details, privacy manifest with required-reason API declarations, permission strings for camera, photos, location, Face ID |
| Subscriptions | Subscription group, localized product names and descriptions, review screenshot, terms and privacy links in the paywall, restore control |
| Metadata | Description, keywords, subtitle, support URL, screenshots for required device sizes, optional preview video |
| Accessibility | Declarations only for features verified on the release build (15.1) |
| Age rating | Questionnaire answered from actual features; no user-generated content at launch |
| Export compliance | Encryption declaration reflecting use of system cryptography |
| Review notes | Explains the demo garage, how to test vault, recording and subscriptions; no hidden features |
| Content rights | Asset manifest complete (7.8); no manufacturer logos or trademarks in assets or screenshots |

### 18.4 Release channels and rollout

TestFlight internal, then external, then a phased release on the App Store with the ability to pause. A rollback is not possible for a shipped binary, so the plan is a feature-level disable flag implemented as a local configuration flag in the build for risky modules (for example recording) and a prepared patch release process (18.6). The flags are compiled in and changeable only by a new build, because there is no server at launch.

### 18.5 Release gates and evidence pack

Gate 4 passes only if every item has evidence attached. Missing evidence is a fail, not a waiver.

| Gate item | Evidence |
| --- | --- |
| Scope | Traceability matrix (19) with every launch requirement at Verified or an approved documented deferral |
| Defects | No open Severity 1 or 2 (16.8); list of open Severity 3 |
| Performance | Measured values against 15.3 on reference devices |
| Accessibility | Results from 16.4 including assisted-user review |
| Security and privacy | 12.4 result, privacy declaration check, policy review |
| Data integrity | E2E29, E2E30, restore drill and migration tests pass |
| Sync (if shipped) | E2E16 pass on two physical devices |
| Subscriptions | E2E28 pass in sandbox |
| Assets | Manifest check and provenance review |
| Store | Metadata, screenshots, review notes, declarations complete |
| Legal | Policy and terms reviewed by a qualified person |
| Approvals | Your explicit sign-off on the evidence pack |

### 18.6 Post-release maintenance

| Activity | Cadence |
| --- | --- |
| Crash and hang review | Weekly for the first month, then monthly, from system-provided reports |
| Support triage | Within an agreed response time you set; redacted diagnostics only with consent |
| OS compatibility | Test on each new iOS beta; patch release when behavior changes |
| Dependency and toolchain | Update Xcode when it becomes required for submission; there are no third-party runtime dependencies to update |
| Data migration | Every schema change ships with a migration test against archived fixture stores |
| Content updates | New archetype models and task templates ship as app updates with manifest and validation |
| Roadmap | Extended modules enter only through their gate (8.6) |

A maintenance burden of unknown size follows launch; it is not included in the 47 to 82 person-week estimate.

## 19. Requirements traceability matrix

The matrix links each requirement to its source, where this plan specifies it, the screens and milestone that implement it, and how it will be verified. Status uses the classes: Planned (not yet implemented), Implemented, Verified (with evidence class from 16.1), Partially verified, Blocked, Deferred, Not applicable. Nothing is implemented yet, so every row is Planned; rows that depend on an unresolved spike are marked Planned, gated. The matrix is exported to a tracking sheet in M02 and updated at every milestone exit.

### 19.1 Review recommendations

All 21 recommendations from the review are adopted. C, T and P identifiers are those of that review.

| ID | Recommendation | Plan sections | Screens | Milestone | Verification | Status |
| --- | --- | --- | --- | --- | --- | --- |
| C1 | Blueprint Line vehicle system | 3.2, 5.1, 7.1 | GA01, CA02, OB07 | M01, M03 | D, R; body-type recognition panel | Planned |
| C2 | Studio-Lift for owner photos | 5.2, 7.1 | GA13, OB07, GA09 | M00 spike, M03 | D, R; 40-photo set; E2E23 | Planned, gated |
| C3 | Odometer Wheel with accessible equivalent | 5.3 | CA11, OB06, IN07, SH02 | M01 | D, F; E2E22 | Planned |
| C4 | Named motion language with haptic and sound motifs | 6 | All | M01 | D, R; E2E27 | Planned |
| C5 | Hero numeral in an expanded system width | 4.3, 5.4 | GA01, IN01 | M01 | F, D | Planned, gated by API check |
| C6 | Liquid Glass stance | 4.5 | All system chrome, DR07, GA03 | M01 | R, D | Planned |
| C7 | Corrected color tokens, full dark set | 4.2 | All | M01 | F in CI, R | Planned |
| C8 | Friction reducers | 8.2 | CA23, SH02, IN03, VA05, PR20 | M03 to M05, M09 | D, F | Planned |
| C9 | Labeled demo garage | 5.6, 13.11 | OB12 | M03 | S, D, B; E2E21 | Planned |
| C10 | Service Passport at launch, tamper-evident history | 5.10, 11.4 | SH11, GA10 | M09 | F, D; E2E26 | Planned |
| C11 | Optional on-device intelligence | 8.3 | SH02, IN03 | M09 | D | Planned, gated by availability |
| T1 | Immutable events with derived state | 10.1, 11.4 | All data screens | M02 | F | Planned |
| T2 | Persistence and sync spike on the conflict question | 11.4, 11.5, 17.2 | SH06, PR07, OB10 | M00, M10 | D; E2E16 | Planned, gated |
| T3 | Routes as chunked files with a database index | 10.7, 11.4 | DR03 to DR06 | M00 check, M07 | D | Planned |
| T4 | Notification scheduling window and Live Activity limits | 8.5, 10.8 | CA19, CA24, SH03, DR03, DR11 | M04, M07 | F, D; E2E24 | Planned |
| T5 | Vault recovery key, key excluded from sync | 10.6, 12.4 | VA08, PR09, PR21 | M00 decision, M06 | D; E2E25 | Planned |
| P1 | Hero Slice before broad design | 17.2 | GA01, CA08, CA11 | M01 | D, B | Planned |
| P2 | Tiered design plan | 17.4 | All | M01 | R | Planned |
| P3 | Re-baseline the estimate after the slice | 17.3 | Not applicable | End of M01 | R | Planned |
| P4 | Known and unknown table instead of numeric self-scores | 22 | Not applicable | Final audit | R | Planned |
| P5 | Competitor teardown; portfolio assets | 2.2, 2.6, 17.2 | Not applicable | M00; assets in M11 | R | Planned |

### 19.2 Baseline and cross-cutting requirements

These carry forward the approved v1.1 intent.

| ID | Requirement | Plan sections | Screens | Milestone | Verification | Status |
| --- | --- | --- | --- | --- | --- | --- |
| R01 | Every launch workflow works offline with no account | 10.1, 11.4 | All launch screens | M02 onward | S, D; airplane-mode runs | Planned |
| R02 | Unknown is distinct from measured and from zero | 10.1, 10.2, 14.2 | CA01, CA03, GA01, IN01 | M02, M04 | F | Planned |
| R03 | No fabricated health scores, diagnostics, fitment, delivery or availability | 3.4, 8.6, 10.8 | GA01, CA01, CA20 to CA22, EX07 to EX11, SH03 | All | R, F; release audit | Planned |
| R04 | Maintenance engine rules and earliest-due selection | 10.2 | CA01 to CA19 | M04 | F with 12 fixtures | Planned |
| R05 | Odometer integrity with corrections and replacement segments | 10.2 | CA10, CA11, CA23 | M04 | F | Planned |
| R06 | Decimal money, per-currency totals, stated formulas | 10.3, 10.4 | IN01 to IN16 | M05 | F | Planned |
| R07 | Document vault with unlock, recovery and honest limits | 10.6, 12 | VA01 to VA10, PR09, PR21 | M06 | D, R | Planned |
| R08 | Drive recording with visible state, privacy and gaps | 10.7, 5.8 | DR01 to DR13 | M07 | D | Planned |
| R09 | 3D only on supported assets with honest fallback | 7 | GA03, ST01 to ST11 | M08 | D, R | Planned |
| R10 | Subscription entitlement and history retained after downgrade | 2.5, 10.9 | PR10 to PR12 | M09 | F, D; E2E28 | Planned |
| R11 | Free, complete export and safe import | 10.10, 8.4 | PR08, PR20, SH07, SH08 | M02, M10 | F | Planned |
| R12 | Accessibility parity | 15.1, 16.4 | All | All | D, R | Planned |
| R13 | Performance budgets met on physical devices | 15.3, 15.4 | All | All | D | Planned |
| R14 | Security and privacy controls | 12 | VA, PR06, PR09, SH08 | All; M10 gate | R, D, F | Planned |
| R15 | Optional iCloud sync with honest status | 11.5 | PR07, SH06, OB10 | M10 | D; E2E16 | Planned, gated |
| R16 | Widgets, Live Activities, App Intents | 8.5 | Extensions, DR03, SH02 | M09 | D | Planned |
| R17 | Extended modules only through their gates | 8.6, 13.10 | CA20 to CA22, DR14, EX01 to EX17 | M12 | Per gate | Deferred |
| R18 | Reduce Motion, haptics and sound parity | 6.7, 6.3, 6.4 | All | M01 onward | D | Planned |
| R19 | Localization readiness | 15.2 | All | M02 onward | F, R | Planned |
| R20 | Share outputs redacted by default and verified | 5.10, 8.4, 12.2 | GA08, DR12, SH08, SH11 | M08, M09 | F, D; E2E26 | Planned |
| R21 | Honest labeling of generic assets and samples | 5.1, 7.1, 13.11 | GA01, OB12, ST01 | M01, M03 | R | Planned |
| R22 | Brand and identity consistent | 3, 4 | All | M01 onward | R | Planned |
| R23 | Release gates with evidence pack | 18.5 | Not applicable | M11 | R | Planned |
| R24 | Provenance and licensing for every asset | 7.8 | Not applicable | Assets track | F in CI, R | Planned |

### 19.3 Coverage of the consolidation request

| Requested element | Where addressed |
| --- | --- |
| Creative direction and frontend UX | 3, 4, 5, 9, 14 |
| Innovative features and Apple ecosystem | 8 |
| Custom 3D and Blender pipeline, verified not assumed | 7, with verification status in 7.4 |
| Verified 2026 technology and engineering | 11, 23 |
| Complete motion, interaction and haptic system | 6 |
| Screen-by-screen specification | 13, 14 |
| Roadmap and traceability | 17, 19 |
| Testing and App Store readiness with gates | 16, 18 |
| Critical audit and readiness assessment | 22 |
| Limitations, unresolved items, dependencies and approvals disclosed | 0, 21, 22 |

No requirement in 19.1 or 19.2 is marked Implemented or Verified. That status can only be earned by running the verification named in its row.

## 20. Risk register

Likelihood (L) and impact (I) are my judgments on a three-level scale (Low, Medium, High), not measurements. Each risk has an early signal that tells you to act and a pre-decided response. The register is reviewed at every gate.

| ID | Risk | L | I | Mitigation | Early signal and response |
| --- | --- | --- | --- | --- | --- |
| K01 | Effort exceeds the 47 to 82 person-week range; a solo build stalls | High | High | Hero Slice first; tiers; milestones that each ship working software; re-baseline after M01 | Throughput in M01 below the low end of the plan: cut Extended scope and defer M09 intelligence, never core integrity |
| K02 | Data-entry friction makes owners stop logging | High | High | Friction reducers (8.2); notification actions; demo garage; defaults | Median time on the log-fuel journey above target in the five-owner test: redesign quick-add before building more modules |
| K03 | A fabricated or misleading figure reaches a screen (health, fitment, delivery, estimate shown as fact) | Medium | High | Honesty rules (3.4, 8.6, 10.8); every estimate labeled; release audit | Any occurrence is Severity 1 and blocks release |
| K04 | Sync spike fails or conflicts are lost | Medium | Medium | Events are immutable; spike with two devices; local-only fallback | Spike fail in M00: ship local-only and move sync to extended |
| K05 | Persistence layer is weak under load, migration or extension access | Medium | High | Store spike with 50,000 events; SQLite alternative kept open | Query or migration failures in M00: switch store before M02 |
| K06 | Blender to USDZ pipeline fails or tool versions differ from assumptions | Medium | Medium | Presence only is verified (7.4); round-trip spike; fallback conversions | Spike fail: reduce Tier 2 to fewer archetypes; Tier 0 and Tier 1 are unaffected |
| K07 | Studio-Lift results look poor on many real photos | Medium | Medium | 40-photo test; honest fallback; owner adjustment | Fewer than 30 of 40 acceptable: demote to optional crop tool |
| K08 | Motion does not feel right or drops frames on older devices | Medium | High | Hero Slice on device; budgets; Reduce Motion parity | Hitches on the iPhone 11 class device: simplify the sequence, never remove the information |
| K09 | Reminders unreliable because of the pending limit or user settings | Medium | Medium | Window and queue (10.8); honest copy; CA24 | Armed count differs from system pending count in tests: fix before M04 exit |
| K10 | Vault key loss causes permanent document loss | Medium | High | Recovery key with confirmation; clear limits; export | Owners skipping key confirmation in beta above a threshold you set: change the flow |
| K11 | Privacy or location mishandling | Low | High | Minimal collection; permission scoping; redaction defaults; review | Any location in logs or exports is Severity 1 |
| K12 | App Store rejection or delay (subscription terms, privacy details, minimum functionality, review notes) | Medium | High | Checklist (18.3); demo garage; clear paywall; staged submission | Rejection reason triggers a fix cycle; budget two weeks of slack in M11 |
| K13 | Competitors, including a free incumbent with a very large user base, make the paid tier hard to sell | High | Medium | Price tests; free export; design as differentiator tested in interviews | Interview and price-test results unfavorable: revise the Pro split before M09 |
| K14 | Pricing hypothesis is wrong | High | Medium | Three price points, localized product data | Conversion below your viability threshold after beta: adjust |
| K15 | Toolchain or OS volatility (Xcode and iOS point releases, API changes) | Medium | Medium | Pinned versions, availability guards, beta testing of each release | Build break after update: pin and patch before adopting |
| K16 | Trademark or design-right exposure in 3D, brand, screenshots | Medium | High | Original archetypes; no logos; manifest; legal review | Any real-model asset without cleared rights is excluded from release |
| K17 | Custom controls fail accessibility | Medium | High | Numeric alternative; adjustable trait; assisted-user review | Failure in a VoiceOver script blocks the milestone |
| K18 | Battery or thermal cost of recording and showroom | Medium | Medium | Low accuracy defaults, pauses, quality steps | Measured drain above budget: lower sampling or limit duration |
| K19 | Liquid Glass transparency setting reduces legibility of floating controls | Medium | Medium | Opaque fallbacks; test at most transparent setting (4.5) | Contrast failure in review: replace glass with solid on that control |
| K20 | Bus factor and fatigue; single developer, coursework or other commitments | High | Medium | Written decisions, small milestones, scope gates | Two consecutive missed milestones: cut scope at the next gate |
| K21 | Legal and regulatory exposure (privacy law, consumer rules for subscriptions) | Medium | Medium | Qualified review; accurate disclosures | Review finds gaps: fix before submission |
| K22 | Unverified external facts in this plan change or prove wrong (versions, limits, press reports) | Medium | Low | Verification log (23); M00 checks | Any mismatch updates the plan and the affected estimate |
| K23 | Asset licensing gap (fonts, sounds, environment maps, illustrations) | Low | Medium | Provenance manifest and CI check | Missing manifest entry fails the build |
| K24 | Community, workshops or parts modules launched without operational readiness | Low | High | Gates (8.6); not in launch builds | Any attempt to ship early requires a written gate pass |

Residual risk after mitigation is not estimated numerically. The three risks I would watch first are K01 (effort), K02 (data-entry friction) and K03 (misleading figures), because each can undermine the product's core promise even if everything else goes well.

## 21. Reconciliation, open decisions and dependencies

This section records where v2.0 differs from v1.1, what needs your decision, and everything outside my control that the plan depends on.

### 21.1 Reconciliation log

| Topic | v1.1 | v2.0 | Reason |
| --- | --- | --- | --- |
| Screen IDs | 142 total, 122 launch | 149 total, 128 launch (7 added: OB12, GA13, CA23, CA24, PR21, SH11, EX17) | New features from the review (13) |
| Color tokens | Orange and titanium pairs below 4.5:1 | Corrected tokens and a full dark set | Computed contrast failures (4.2) |
| Garage hero number | Health-style number in the earlier Poster direction | Kilometers to the next due item | A health score cannot be measured honestly (3.4) |
| Motion | Duration table | Spring, curve, sequence and haptic tokens (6.2). v1.1 durations are retained as ceilings where they exist; if any v1.1 value conflicts with 6.2 when the table is imported into the motion package, 6.2 governs and the difference is logged here | Verifiable motion language |
| Effort | 31 to 56 person-weeks | 47 to 82 person-weeks | Added slice, spikes, archetype models, vault recovery, reminder window, Service Passport and test scope (17.3) |
| Design effort | All screens designed in M01 | Hero Slice, then tiers (17.4) | Prove feel before breadth |
| Service Passport | Extended | Launch as SH11; verified transfer stays extended as EX12 | Reuses report export; high resale value |
| Routes | A location sample entity per point | Track files with a database index (11.4) | Row volume and an internal contradiction in v1.1 |
| Sync conflicts | SwiftData automatic sync, SH06 deferred to a spike | CKSyncEngine path, immutable events, local-only fallback (11.5) | A conflict screen needs control the automatic sync is reported not to give |
| Notifications | Reconciliation without a window | Budgeted window, queue and CA24 (10.8) | Pending-notification limit |
| Vault recovery | A user-held recovery mechanism, unspecified | Recovery key flow and PR21 (10.6) | Specification gap |
| Self-assessment | Numeric scores of 9.x | A known and unknown table (22) | Scores were not measured |
| Toolchain | Xcode 27.2 listed and 27.3 in beta | Only Xcode 27.1 confirmed (11.1) | I could verify 27.1 only |
| Competitors | No analysis | Added with unverified secondary data (2.2) | A strategy needs it |
| Pricing | 4.99 per month, 39.99 per year | Retained as the upper test cell (2.5) | No willingness-to-pay evidence |
| Universal states | Short list in v1.1 section 31 | Full matrix in 14.2 | Completeness |

### 21.2 Decisions for you

Each has my default, so work can proceed if you do not answer. None changes an approved v1.1 requirement.

| ID | Decision | My default | If you choose differently |
| --- | --- | --- | --- |
| D1 | Adopt all 21 review recommendations as written | Adopted | Name the ones to revert; sections and effort shift accordingly |
| D2 | The six launch archetype models: hatchback, sedan, SUV, pickup, coupe, motorcycle | As listed | Changes M08 effort and the assets track |
| D3 | Pro price points to test | Three annual price cells at or below the v1.1 figure | A single fixed price removes the test but raises risk |
| D4 | Launch language | English only; Sinhala and Tamil later | Adding languages before launch adds review time |
| D5 | Sync | Ship only if the M00 spike passes | Local-only launch is complete without sync |
| D6 | CI service | Decide in M00 on cost and Xcode 27.1 availability | Local scripts are acceptable for a solo project |
| D7 | Product name | Keep GARAGE. until a trademark and App Store availability check | Rename; wordmark and icon rework |
| D8 | Apple Watch | Extended, not launch | Moving it to launch adds a separate target and test scope |
| D9 | Portfolio assets (README, recordings, screenshots from real builds) | Produced in M11, never from mockups presented as the app | Skip or move earlier |
| D10 | Telemetry | None at launch; opt-in aggregate counters only if you later choose | Adding it requires a privacy declaration review |

### 21.3 External dependencies, approvals and open items

| Item | Why it matters | Who | Needed by | Status |
| --- | --- | --- | --- | --- |
| Apple Developer Program membership | TestFlight, CloudKit container, App Store | You | M00 for CloudKit and device installs; M09 for subscriptions | Unknown |
| Paid Applications Agreement, banking and tax forms | Required before subscriptions can be sold; requirements for your country not checked by me | You | M09 | Unverified |
| Mac on macOS Tahoe 26.6 or later with Xcode 27.1 | Build and test | You | M00 | Unverified (Xcode presence observed, version not) |
| Blender version, headless run and USD export | Asset pipeline (7.4) | You | M00 | Unverified |
| Physical test devices: an iPhone 11 class, a mid-range and a current phone | Haptics, frame pacing, battery, camera, location | You | M01 | Unknown |
| Owner interviews, 8 to 12, including Sri Lankan and Japanese-import owners | Strategy validation (2.6) | You | M00 | Not started |
| Photos for the Studio-Lift test set, 40, with rights to use | Spike and tests (5.2) | You | M00 | Not started |
| Legal review of privacy policy, terms, subscription disclosures, name and design rights | Submission (12.3, 18.5) | A qualified person | Before M11 | Not started |
| Security reviewer and scope | Gate in 12.4 | You or a third party | M10 | Open |
| Assistive-technology users for review | 16.4 | You | M10 | Open |
| Hosting for privacy policy and support pages, and a support address | Submission and PR13, PR14 | You | M11 | Open |
| Native readers for Sinhala and Tamil | Post-launch localization (15.2) | You | After launch | Open |
| App Review outcome | Release | Apple | M11 | Outside our control |
| iCloud and any push entitlements | Sync and Live Activities | Apple, through your developer account | M00, M09 | Unverified |
| CarPlay entitlement | Only if CarPlay is ever pursued | Apple | Not planned | Not applicable |
| Rights for any exact-model 3D asset | Extended module (8.6) | You, with legal advice | Before any such asset ships | Not started |
| Your weekly available hours | Schedule realism (17.3, K20) | You | M00 | Unknown |

### 21.4 Unresolved requirements and facts I could not confirm

| Item | Resolve in |
| --- | --- |
| Exact SwiftUI and Vision API names and iOS 26.0 availability for features in 4.3, 5.2, 6.2 and 8.3 | M01 |
| Whether iOS 27 adds a user-adjustable Liquid Glass transparency control, per press only | M01 |
| The pending local notification limit and Live Activity duration limits | M00 |
| Current App Store Connect accessibility and privacy declaration formats | M11 |
| Final logo mark, authored haptic patterns and sounds | M01 and the assets track |
| Competitor prices and user numbers, seen only through one secondary article | M00 teardown |
| Whether SwiftData holds the ledger acceptably | M00 spike |
| Whether Xcode 27.2 or later exists and is required | M00 |

## 22. Final audit and implementation-readiness assessment

This is a plan. Nothing in it has been built, run, rendered, installed or tested, so no feature is implemented or verified. This section separates what is known from what is not. It replaces the numeric self-scores v1.1 used (P4), because those scores had no measurement behind them.

### 22.1 Verdict

| Question | Answer |
| --- | --- |
| Complete enough to start work? | Yes for M00 (discovery, spikes, toolchain checks) and M01 (Hero Slice). |
| Ready for the full build from M03? | No. The M00 and M01 gates (17) must pass, and the items in 21.3 and 21.4 must be resolved or accepted in writing. |
| App Store ready? | No. There is no app and no release gate (18.5) has been run. |
| Award-caliber design? | Not established. No design has been seen on a device or reviewed by anyone but its author. This plan aims at that standard and does not claim it. |
| Free of errors? | No claim. The author audited this plan, which finds fewer faults than an independent reviewer would. 22.3 lists what the audit found. |

### 22.2 Known and unknown, by area

Evidence classes follow section 16: F fixture test, S simulator, D physical device, R human review, B beta. Status words: Unverified means specified and nothing run. Partially verified means some inputs were checked against a source or by computation, but not the software. Incomplete means a known gap. Blocked means it waits on something outside the plan.

| Area | Known, and how | Unknown | To close | Status |
| --- | --- | --- | --- | --- |
| Creative direction (3, 5) | A written thesis, a swap test and three compared concepts | Whether it looks and feels distinctive when drawn and animated; whether the Blueprint Line holds across the six archetypes | R, D in M01 | Unverified |
| Color tokens (4.2) | Every pair in the table was recomputed with the WCAG relative-luminance formula on 09 Dec 2026 and meets its threshold | Appearance on real displays, over photography and glass, with Increase Contrast and Reduce Transparency | S, D in M01 | Partially verified |
| Motion, haptics, sound (6) | Named tokens with durations, springs, sequences and Reduce Motion substitutes are specified | Whether they feel right; authored haptic patterns; frame and battery cost; interruption behavior | D in M01 | Unverified |
| 3D and Blender (7) | Blender and Xcode are installed on the connected Mac (observed 09 Dec 2026) | Blender version, headless run, USD export, RealityKit load of an exported model, archetype modeling effort | S, D in M00 | Unverified |
| Features and Apple ecosystem (8) | Feature rules and gates are specified; Apple documents CKSyncEngine from iOS 17 and leaves server-record conflicts to the app | Exact API names and iOS 26.0 availability for Vision subject lift, Foundation Models, Live Activity limits and App Intents shapes | R of documentation, S, D at each module | Partially verified |
| Screens (9, 13, 14) | A registry of 149 IDs (128 launch), a sitemap, the universal contract, full contracts for the seven new screens and one worked example (GA01) | A bespoke specification for each remaining screen and every designed layout. Anything v1.1 says about a screen beyond its name and group stays in force and is not restated here | R in M02, tiered as in 17.4 | Incomplete |
| Maintenance and cost rules (10) | Rules are specified; 1 mile = 1.609344 km is a definition | No fixture tests exist; odometer rollback, multiple owners and unit changes mid-history are listed but untested | F in M03 | Unverified |
| Data, ledger and sync (11) | A design, and the CKSyncEngine facts above | Whether SwiftData holds the ledger acceptably; how sync conflicts behave; the pending-notification limit; Live Activity limits | F, S, D in M00 | Unverified |
| Security and privacy (12) | Controls are specified; there is no server at launch | No second-person review, no penetration test, no specialist review of the vault construction, current privacy declaration formats unchecked | R and an external reviewer in M10 | Unverified |
| Accessibility (15) | Targets and tests are defined | No assistive-technology testing; glass legibility untested | D, R with users in M10 | Unverified |
| Localization (15) | English at launch, Sinhala and Tamil after professional review | Layout under longer strings; native review | R after launch | Incomplete by plan |
| QA plan (16) | Test layers, evidence classes and 30 end-to-end journeys are defined | Nothing has been run | F, S, D, B | Unverified |
| Roadmap and estimate (17) | Milestones and gates; the phase totals add to 47 and 82 person-weeks | No benchmark stands behind the ranges; your weekly hours are unknown | Re-baseline after M01 | Estimate |
| Market and pricing (2) | A competitor list from one secondary article | Willingness to pay, retention and acquisition; competitor prices | Interviews and price test in M00, B | Unverified |
| Release (18) | A working checklist | Current App Review Guidelines, App Store Connect requirements, privacy declarations and entitlements were not checked line by line | R in M11 | Incomplete |
| Legal and name | Not started | Trademark and name availability, privacy policy, terms, subscription disclosures, design rights | R by a qualified person | Blocked on you |

### 22.3 What this audit found and changed

| # | Finding | Action | State |
| --- | --- | --- | --- |
| 1 | Section 1 listed a forum-reported SwiftData sync limitation under verified facts, but only a search snippet was seen | Relabelled Unverified in section 1; the related headline risk reworded | Fixed |
| 2 | 9.7 said every ID sits under one tab or group, but first run and the extended band are shown apart | Reworded | Fixed |
| 3 | 10.3 called display rounding banker-neutral half-up, which is not a defined term | Now round half up at display only | Fixed |
| 4 | 18.4 called a compile-time flag a kill switch | Renamed a disable flag; the text already says a change needs a new build | Fixed |
| 5 | The M11 scope omitted the portfolio README and recordings promised in P5 | Added to the 17.3 row | Fixed |
| 6 | Contrast values in 4.2 | Recomputed by script; they match the table | Confirmed |
| 7 | Counts: 149 screen IDs (12, 13, 24, 14, 16, 10, 11, 21, 11, 17), 128 launch, 21 not at launch; effort phases sum to 47 and 82 | Recomputed; consistent | Confirmed |
| 8 | Per-screen specification exists only as registry, universal contract, seven new contracts and one example | Not closed here: writing 142 bespoke screen specs belongs with the M02 design tiers | Open |
| 9 | No independent reviewer has read this plan | A second reader is recommended before M03, preferably an iOS engineer | Open |

### 22.4 What would change this assessment

The assessment moves only on new evidence: the M00 spike results (persistence, sync, notification limits, Blender and Xcode versions, Studio-Lift on 40 owner photos), the M01 Hero Slice running on at least one real iPhone with frame pacing and haptics recorded, owner interviews, and an independent review. Until those exist, each Unverified row stays Unverified.

### 22.5 Claims this plan does not make

It does not claim perfection, zero bugs, absolute security or privacy, App Store approval, a particular review score, an award, or that any effort figure is accurate. Where a figure has no source, it is labelled Estimate or Assumption. Where a source was not opened, it is labelled Unverified.

## 23. References and verification log

All checks below were made on 09 Dec 2026. Anything older than 30 days when work starts should be re-checked in M00.

### 23.1 Opened and read

| Source | What it established | Kind |
| --- | --- | --- |
| [Xcode 27.1 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-27_1-release-notes.md) | Build 27A9275, released 15 Oct 2026, Swift 6.4, requires macOS Tahoe 26.6 or later | Primary |
| [CKSyncEngine documentation](https://developer.apple.com/documentation/cloudkit/cksyncengine-5sie5.md) | Available from iOS 17; the app resolves server-record conflicts; needs the iCloud and CloudKit entitlement and Remote Notifications | Primary |
| [Apple Newsroom, 2026 Apple Design Awards](https://www.apple.com/uk/newsroom/2026/06/apple-reveals-winners-of-the-2026-apple-design-awards/) | Six categories; 2026 winners and what the visuals and interaction winners were praised for | Primary |
| [MacRumors, iOS 27 feature support](https://www.macrumors.com/2026/09/09/which-iphones-support-every-ios-27-feature/) | iOS 27 supports iPhone 11 and later, the same list as iOS 26 | Secondary |
| [Editorialge, car maintenance tracker apps](https://editorialge.com/car-maintenance-tracker-apps/) | Competitor names, claimed prices and one claimed user count | Secondary, prices unconfirmed |
| Device probe of the connected Mac | Blender and Xcode are installed; versions not read | Observation |
| The v1.1 blueprint you attached (55 pages) | The approved baseline, read in full | Your document |

### 23.2 Seen only as search snippets

These informed the plan but were not opened in full, so they carry no weight as verified facts.

| Source | Claim | Handling |
| --- | --- | --- |
| [Apple Developer Forums thread 751480](https://developer.apple.com/forums/thread/751480) | SwiftData with CloudKit mirroring gives no custom conflict resolution | Unverified; the M00 spike decides (11.5) |
| Press report on an iOS 27 Liquid Glass transparency control | A user-adjustable transparency setting | Unverified; legibility is tested at the most transparent setting regardless (4.5) |
| Other competitor roundups | Competitor features | Not relied on |

### 23.3 Not checked at all

| Item | Where it matters | Resolve in |
| --- | --- | --- |
| Pending local notification limit (the plan assumes 64) | 10.8 | M00 |
| Live Activity duration and update limits | 8, 10.8 | M00 |
| Foundation Models framework availability and constraints | 8.3 | M01 |
| Vision subject-lift API names and iOS 26.0 availability | 5.2 | M01 |
| Expanded-width type API on the chosen deployment target | 4.3 | M01 |
| Whether Xcode 27.2 or 27.3 exists | 11.1 | M00 |
| Current App Review Guidelines and App Store Connect requirements | 18 | M11 |
| StoreKit 2 behavior on the final deployment target | 8, 18 | M09 |

### 23.4 Computations

| Computation | Method | Result |
| --- | --- | --- |
| Contrast ratios in 4.2 | WCAG relative luminance, script run on 09 Dec 2026 | Every listed pair equals the table and meets 4.5:1 for text or fill labels |
| v1.1 failing pairs | Same method | White on orange 3.47, orange on porcelain 3.23, titanium on porcelain 3.88, amber on porcelain 3.77, red on Midnight 2.97, green on Midnight 3.30 |
| Screen counts | Sum of the group sizes in 13 | 149 total, 128 launch, 21 not at launch |
| Effort | Sum of the milestone ranges in 17.3 | 47 to 82 person-weeks; about 11 to 19 months at full-time 40 hours a week, about 29 to 51 months at 15 hours a week |
| Price comparison | 39.99 divided by 17.99 and by 7.99 | 2.2 and 5.0 times those two claimed competitor prices; the prices themselves are unconfirmed |

### 23.5 Method notes

Every external page was treated as data, not instruction. Where a source disagreed with an earlier belief, the source won. Labels follow section 0: Verified means checked against a primary source on the date above, and nothing in this plan is labelled Verified on the strength of a snippet.
