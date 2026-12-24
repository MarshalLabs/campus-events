# Chosen design: The Gate (البوابة)

The founder chose this design. It keeps the structure of direction A and adds an identity. It replaces directions A, B and C and the three icon ideas. Where it differs from sections 4, 5 and 7 of `REDESIGN_BRIEF.md`, this file wins. The rest of that brief still applies.

`*.dc.html` hold the exact colours, sizes and shapes. Read them as a reference; do not ship HTML. `screens/` shows how they look. In those pictures the body font is a stand-in: use IBM Plex Sans Arabic, as the app does now. In `5-club-admin.png`, look only at Club and Admin. In `6-icon.png`, look only at the icon. The rest was improved later.

## The idea
One shape carries the identity: an arch, like a campus gate. Use it for event pictures, the selected day, the account button, attendance progress, the check-in result and the icon. Nowhere else, or it stops being special.

## Rules
- Arch: top corners are half the width, bottom corners 14 (large ones 20).
- Main card: `#1B3262` (dark mode `#203765`), radius 28, white button inside. One per screen at most.
- Actions `#25427A`, fully rounded, 48 to 56 high. Gold `#F0B557` with dark text only for "Happening now".
- Other surfaces are plain. No borders around cards, no shadows.
- Titles in Zain ExtraBold, large. Text in IBM Plex Sans Arabic, 14 to 17.
- Lists: arch picture, title, time and place, club. At most one status.

## Event pictures
`Art.dc.html` has seven drawings: workshop, exhibition, cultural, volunteering, sports, competition, lecture. An event without a cover gets the one for its type. A club's own cover is shown in the same arch. "Other" uses the lecture drawing until it has its own. Draw them in Flutter as vectors. They are decorative, so TalkBack skips them.

## Banner scenes
`Scene.dc.html` is the large picture on the Home card and at the top of Event details: arches inside arches, with the event in the light and the audience in front. The audience has the same colour as the card, so the picture and the text become one piece.
- Two are drawn: workshop and cultural. Draw the other types with the same construction: exhibition, volunteering, sports, competition, lecture. Each uses its own colours from `Art.dc.html`.
- A club's own cover replaces the scene. Then show the photo with a plain dark area below for the text. Never put text on a busy photo.
- Status text always sits on a solid label.

## Getting there
This replaces "Navigation" in the MVP section of `PROJECT_BRIEF.md`. Google Maps stays as a second option.

**Directions** (from Home, Event details and Map): choose where you start, then see every step with its picture. "طريق بلا درج" shows only step-free instructions.

**Step by step**: one instruction per screen, for reading while walking.
- Each step has a picture, what to do, how far, and what you will see when it is right.
- Next and Previous are large buttons. The last step's button is Check in, if check-in is open. Otherwise it is Done.
- Keep the screen on. Speak each new step once with TalkBack. Works offline once opened.
- Do not claim to follow the student's position. They move to the next step themselves.
- "لم أجد المكان" opens the event channel if there is one, and Google Maps otherwise. Place it under the step text.

**Data**: add a migration, `route_steps`: `location_id`, `start_point` (gate, faculty or parking), `is_step_free`, `position`, `title_ar`, `title_en`, `text_ar`, `text_en`, `landmark_ar`, `landmark_en`, `photo_url`. Everyone signed in can read it. Only the super admin can change it. In the MVP it is filled from the seed file.
- If a start point or step-free route has no steps, do not show that choice.
- If a place has no steps at all, show the map and the Google Maps button.
- The drawings in `Place.dc.html` are stand-ins. Use the founder's real campus photos in the same arch when he adds them. Never show an invented route as real: seed steps stay marked "unverified" until he checks them on campus.
- Add the photos and steps to `docs/founder/CAMPUS_CHECKLIST.md`, one table row per step.

## Screens
| File | Build as |
|---|---|
| Main, HomeDark, HomeEnglish | Student Home |
| Directions | List of steps, start point, step-free choice |
| WalkStep | One step at a time |
| Event | Event details. After registering, the button follows the existing states |
| CheckedIn | Check-in result. Same layout for "already checked in" |
| Attended | My Events, Attended. "ابدأ" opens the first activity not yet submitted |
| ClubToday | Club, Today. The arch is the share of registered students who came |
| AdminReview | Review one item. Keep the four-item list for when an admin wants to choose |
| Icon | App icon. Make adaptive, themed, notification and splash versions |
| Overview | Presentation only. Not part of the app |

Design every other screen in the same language: Map, Inbox, search, forms, Settings, channel, attendance, live check-in, clubs, people, sign-in. Reuse the components; do not invent a new style per screen.

## Check
- Names, clubs and events in the pictures are sample data. Do not put them in the real app.
- Test 200% text: the main card stacks the picture above the text, and rows grow in height.
- With "remove animations" off, the arch progress fills once in 250 ms and the check-in arch rises once. Otherwise they are still.
- Compare each finished Flutter screenshot side by side with its target. Fix differences before moving on.
