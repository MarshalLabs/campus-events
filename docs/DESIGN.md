# Design

Screens drawn by the real app with fake data are in [screens/](screens/): Arabic in light mode, English in dark mode. Redraw them with
`flutter test test/widget/shots_test.dart --run-skipped`.

## Idea

Home is a day's timetable. Times stand on a rail at the start edge, as on a lecture schedule, and a gold dot marks what is happening now. My Activities and the absence details look like a ruled paper form, in the same order as the real one, because students copy from them.

## Colours

Tokens are in `lib/core/theme/tokens.dart`. The blues and the gold come from the university website (see UNIVERSITY.md). Widgets use roles, never hex values.

| Role | Light | Dark | Used for |
|---|---|---|---|
| background / surface | `#F5F7FB` / `#FFFFFF` | `#0F1A30` / `#182544` | Page, cards |
| header | `#25427A` | `#152347` | Home header, sign-in, check-in success |
| primary | `#25427A` | `#A9C1F0` | Main button, times, links |
| accent (gold) | `#E7A33C` | `#F0B557` | Only "now", new items and the scan frame. Always a fill with dark text |
| success, warning, danger | green, brown, red | light versions | Status, always with an icon and words |

Every text pair is tested at 4.5:1 or more.

## Type and space

Zain for titles (18 to 34), IBM Plex Sans Arabic for text (12 to 16). Spacing is 4, 8, 12, 16, 24, 32, 48. Touch targets are at least 48 dp.

## Rules

- One main button, fixed at the bottom. It changes with the event: Register, Join the waitlist, Get directions, Check in, Attended.
- Each screen has loading, empty, error and offline states from the same few widgets (`lib/core/widgets/ui.dart`).
- At large text sizes the time moves above the title, so cards keep their full width.
- Points are "Recorded in app". The word "official" is never used for them.
- "Submitted on paper" is described as the student's own note.

## Screens

| Brief | Route | Image |
|---|---|---|
| 1 Sign in, code, onboarding | `/signin`, `/code`, `/onboarding` | signin, code, onboarding |
| 2 Home | `/home` | home |
| 3 Search and filters | `/search` | search |
| 4 Event details | `/event/:id` | event, event-new |
| 5 Confirmation | sheet on event details | |
| 6 Map | `/map`, `/event/:id/map` | map, event-map |
| 7 My Events | `/my` | my-events |
| 8 Scan and result | `/scan` | scan |
| 9 My Activities | `/activities` | activities |
| 10 Organizer | `/organizer/…` | club, manage, event-form, live-check-in, roster |
| 11 Admin | `/admin/…` | admin, admin-event, admin-external, admin-clubs, admin-people |
| 12 Channel | `/event/:id/channel` | channel, channel-organizer |
| 13 Inbox and settings | `/inbox`, `/notification-settings` | inbox, notification-settings |
| 14 Absence details | `/event/:id/absence` | absence |
| 15 Outside ASU | Home tab, `/external/:id`, `/external-form` | external, suggest, external-form |
