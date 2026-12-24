# Design: The Gate

Chosen by the founder on 24 December 2026. The source is [redesign/target/TARGET.md](redesign/target/TARGET.md). Screens drawn by the real app with fake data are in [screens/](screens/): Arabic in light mode, English in dark mode, and Arabic at 200% text in [screens/large-text/](screens/large-text/). Redraw them with
`flutter test test/widget/shots_test.dart --run-skipped`.

## Idea

One shape carries the identity: an arch, like a campus gate with light inside. It is used for event pictures, the selected day, the account button, the share of people who came, the check-in result, the pictures of the way, and the app icon. Nowhere else.

## Colours

Tokens are in `lib/core/theme/tokens.dart`. Widgets use roles, never hex values.

| Role | Light | Dark | Used for |
|---|---|---|---|
| background | `#FFFFFF` | `#0E0F12` | The page |
| soft | `#F4F5F7` | `#1F2228` | Quiet buttons and notes |
| card | `#1B3262` | `#203765` | The main card, at most one per screen |
| primary | `#25427A` | `#A9C1F0` | Main button, selected tab |
| tint | `#E6EDFA` | `#24324F` | Second button, points panel |
| accent (gold) | `#F0B557` | `#F0B557` | "Happening now" only, with dark text. On the dark blue walking screens it also marks progress, as in the target |
| success, warning, danger | green, brown, red | light versions | Status, always with words |

Text is tested at 4.5:1 or more, icons, borders and focus rings at 3:1.

## Type and space

Zain ExtraBold for titles (18 to 40), IBM Plex Sans Arabic for text (14 to 17). Spacing is 4, 8, 12, 16, 20, 24, 32, 48. Touch targets are at least 48 dp, main buttons 56.

## Parts

| Part | File | Use |
|---|---|---|
| `EventArt`, `EventScene`, `PlaceArt` | `lib/core/art/` | Seven event pictures, their banner scenes, five pictures of the way. Drawn by the app, no image files. TalkBack skips them |
| `MainCard`, `CardButton` | `layout.dart` | The one blue card of a screen and its white button |
| `PictureRow` | `layout.dart` | Every list: picture, title, time and place, one quiet line, at most one status |
| `TabHeader`, `PageHeader`, `PlainPage` | `layout.dart` | The top of a tab, and of a page with a back button |
| `SceneSheet` | `layout.dart` | Event details: the scene with the facts on a sheet over it |
| `ArchProgress` | `layout.dart` | The share of people who came. Fills once in 250 ms |
| `Apart` | `ui.dart` | Keeps texts and headings apart for TalkBack |

A club's own cover photo replaces the drawing, in the same arch.

## Rules

- One main button per screen, near the thumb. It changes with the event: Register, Join the waitlist, Directions, Check in.
- No borders around cards and no shadows. Space separates things.
- A list row shows at most one status.
- Every heading has a level (`headingLevel`). Without it Android does not tell TalkBack that it is a heading.
- Movement takes 150 to 250 ms and stops when the phone asks for less movement.
- At 200% text the main card puts its picture above the text, and rows grow.
- Points are "recorded in app". The word "official" is never used for them.
- A route that nobody walked on campus says so.

## Adding things

A new event type needs a picture and a scene in `lib/core/art/`. The art test draws each one, so a missing or broken drawing fails the tests.
