# Progress

Last updated: 2026-12-24

All ten phases are built. What is left needs people, accounts or a real phone.

## Redesign (branch `redesign`)

The brief is in `REDESIGN_BRIEF.md`. All nine steps are done. The founder chose "The Gate" on 24 December 2026, and every student, club and admin screen now uses it. See [DESIGN.md](DESIGN.md), the [sitemap](redesign/IA.md), the [accessibility check](redesign/ACCESSIBILITY.md) and the pictures [before](redesign/before/) and [after](redesign/after/). The branch is not merged into `main`.

A design review found 20 problems and a code review found 15. All were checked. The two not changed are in the picture the founder chose: gold for walking progress, and the short label "لم تُسلّم". The most serious one is fixed and tested: a wrong seat number could be saved as "no limit", which would have registered the whole waitlist.

Not checked again on the emulator after those last fixes: TalkBack. Tests and screenshots cover them.

## Needs founder

In this order. The first three unblock the rest.

| # | What | Why | Guide |
|---|---|---|---|
| 1 | Ask the university for written permission: name, logo and a pilot with one club | The app must not leave the test team without it | [Letter in Arabic](founder/PERMISSION_LETTER_AR.md) |
| 2 | Interview 5 to 8 students and 2 to 3 clubs | I only have assumptions about what they need | [Questions](discovery/INTERVIEWS_AR.md) |
| 3 | Create the accounts: Supabase, email sending, map tiles, Firebase | The app runs only on this computer now | [Setup guide](founder/SETUP.md) |
| 4 | Send a sign-in code to your real university email | The university may block or hide our emails. Without the code nobody can sign in | Setup guide, step 2 |
| 5 | Walk the campus: 3 to 5 entrances, hall steps, photos | All positions come from OpenStreetMap and are marked "unverified". The hall and its steps are fake | [Checklist](founder/CAMPUS_CHECKLIST.md) |
| 6 | Try the app on 2 real Android phones: scan a code, check location, receive a push | An emulator has no real camera or GPS | [Pilot checklist](founder/PILOT_CHECKLIST.md) |
| 7 | Usability test with 5 students and 2 organizers | Shows if the wording and steps are clear | [Script](founder/USABILITY_TEST.md) |
| 8 | Create the app signing key and keep a backup | Without the key you cannot update the app later | Setup guide, step 5 |
| 9 | Put a privacy contact in the privacy policy, and ask someone who knows Jordanian data law to read it | I wrote it; no lawyer has checked it | `assets/legal/` |
| 10 | Run one real event | The last part of phase 10 | [Pilot checklist](founder/PILOT_CHECKLIST.md) |

Questions for the university: Which email domain do staff use? Who will be super admin? Which clubs belong to which faculty? How long should attendance be kept? Do outside competitions give points? (The app assumes no.)

## Phases

| Phase | Built | Still open |
|---|---|---|
| 1. Discovery | University facts, interview questions, assumptions | Real interviews |
| 2. Requirements | A story and criteria for each feature | |
| 3. Design | Design system, flows, all screens in Arabic and English | Usability test |
| 4. Foundation | Database, access rules, sign-in by code, CI file | A real inbox |
| 5. Discover and register | Home, search, details, seats, waitlist, Google Form | |
| 6. Organizer, admin, Outside ASU | Event form, approval, attendance list, outside events | |
| 7. Map and directions | Campus map, booth pins, directions, hall steps | Real positions |
| 8. Check-in and points | Changing QR code, check-in by hand, points, absence details | A real camera |
| 9. Channels and notifications | Channels, alerts, inbox, reminders, saved data for offline | Push through Firebase |
| 10. System test | Full test run, release build, pilot material | The pilot |

## What was tested, and how

| Check | Result |
|---|---|
| Database rules, every must-pass case that lives there | 193 checks pass |
| The API used directly, as an attacker would, with 8 students racing for the last seat | 14 tests pass |
| App: rules, full user journeys and every screen (Arabic and English, light and dark, normal and 200% text, contrast, 48 dp targets, headings, reading order, failed loading), with a fake server | 598 tests pass |
| Push function, against the local database and a fake Google server | Passes |
| Core loop on an Android 15 emulator with the local server: code by email, sign-up, search, register, check in, activity saved | Passes, in 24 seconds. The test hands the QR code to the app in place of the camera |
| By hand on the emulator, in Arabic: map tiles, Google Maps opens for one place, a notification arrives and opens its event, offline start shows saved data | Works |
| Attendance PDF, 45 names on 2 pages | Looked at, Arabic is correct |
| Release build | Builds (32 MB for most phones). Signing in, Home and live check-in were tried on the emulator, and the screen stays on while the code shows |

A design review and a code review found 17 and 14 problems. All were fixed, and the serious ones have tests.

## Not tested

- The camera reading a code from another phone's screen. On the emulator the test hands the code to the app.
- Location on campus, and the check-in distance.
- Push through the real Firebase, and the push function inside Supabase itself (I ran its code with Node). While the app is closed, no notification arrives until this is set up.
- Email through a real provider.
- Google Maps for each place. One was opened; all use the same code.
- TalkBack with a real person. Labels and reading names are checked by tests only.
- The attendance CSV in Excel. The format is tested, but I did not open it in Excel.
- Many people at once, beyond 8 students racing for a seat.
- iPhone. The MVP is for Android.

## Known limits

- The logo is a placeholder until the university sends the official file.
- The map uses OpenStreetMap's public servers, for development only.
- When buildings are close together, their labels overlap until you zoom in.
- The release app is signed with a test key until you create yours.

## For the next session

`README.md` shows how to run and test. Decisions are in `ASSUMPTIONS.md`. This computer has little free memory: close the emulator before building.
