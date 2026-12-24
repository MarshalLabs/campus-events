# Plan

Source of truth: `PROJECT_BRIEF.md`. This file says how the brief is being built.

| Phase | What gets built | Done when |
|---|---|---|
| 1. Discovery | `UNIVERSITY.md`, `discovery/` (interviews, results template, paper process), `ASSUMPTIONS.md` | Interview material ready, assumptions listed |
| 2. Requirements | `REQUIREMENTS.md`: a story with criteria for every MVP feature | Every feature has one |
| 3. Design | `DESIGN.md`, `flows/`, tokens and shared widgets, usability script | Key screens exist in both languages with all states |
| 4. Foundation | Flutter project, router, l10n, migrations, RLS, seed, CI | RLS tests pass and a code reaches the local inbox |
| 5. Discover and register | Sign-in, home, search, details, registration, My Events | A student registers end to end |
| 6. Organizer, admin, Outside ASU | Event form, approval, registrations, exports, outside events | One club event and one outside event get published |
| 7. Map and directions | Campus map, places, booths, directions | Directions tested for every saved place |
| 8. Check-in and points | Rotating QR, attendance, ledger, My Activities, absence details | Must-pass cases pass |
| 9. Channels, notifications, polish | Channels, inbox, reminders, push stand-in, offline cache, accessibility | Alerts reach students; accessibility tests pass |
| 10. System test | Full regression, Android release build, pilot material | Must-pass cases pass |

## How the server is organised

Rules that must not be bypassed live in PostgreSQL: RLS policies, triggers and `security definer` functions. The app calls those functions; it never decides points, seats or permissions. One Edge Function (`push-dispatch`) sends push messages. The app works without it.

## How testing is organised

- `supabase/tests/`: SQL tests, run inside a transaction and rolled back.
- `test/`: unit and widget tests with fake repositories.
- `test/backend/`: Dart tests against the running local stack, including direct API attacks and the last-seat race.
- `integration_test/`: the app on an Android emulator.
