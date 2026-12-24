# Assumptions and decisions

## To check with people

| # | Assumption | How to check |
|---|---|---|
| A1 | Students miss events because they don't hear about them in time | Student interview, Q1 to Q3 |
| A2 | Students have trouble finding the hall or booth | Student interview, Q5 |
| A3 | Points get lost because the paper step is forgotten | Student interview, Q6 to Q8 |
| A4 | Clubs will replace Google Forms if seats and attendance come for free | Club interview, Q3 to Q5 |
| A5 | A faculty admin will review requests within a day or two | Permission meeting |
| A6 | Outside competitions give no points and no absence excuse | University |
| A7 | The super admin manages clubs with no faculty | University |
| A8 | The university does not plan events inside My ASU | University |

## Decisions made while building

| # | Decision | Why |
|---|---|---|
| D1 | A student number is accepted if it is 1 to 20 digits | The brief only says "digits". The real length is unverified |
| D2 | The domain is checked in the sign-up hook and again in a trigger on `auth.users` | If someone turns the hook off, the trigger still blocks the account |
| D3 | Changing the email of an account is blocked in the database | The university number comes from the email |
| D4 | Server settings live in a `private` schema that the API does not expose; the QR key is generated there when migrations run | No secret in git or in the app |
| D5 | Removing a staff email also removes that person's admin roles, ends their sessions and blocks new sign-ins | "Remove" should mean the access is gone |
| D6 | QR tokens last 45 seconds and the code refreshes every 30 | A scan made just before a refresh should not fail on a slow connection |
| D7 | Check-in opens 30 minutes before the start and closes at the end, unless the organizer changes it | Sensible default |
| D8 | An organizer edit to an approved event goes live without a new approval, as the brief says | Section 4 |
| D9 | A capacity increase promotes waitlisted students at once | Otherwise free seats stay empty |
| D10 | Events move to `completed` by a scheduled job after they end | Nobody has to remember |
| D11 | Reminders are created by `pg_cron` every 5 minutes; each is sent once | Works locally and hosted |
| D12 | Admins can read drafts of clubs they manage, but the approval queue lists only submitted events | Section 8 gives them everything under those clubs |
| D13 | Deleting an account removes the profile, registrations, attendance, points and absence details. The audit log keeps the action without the person | The brief leaves attendance retention to the university; until it decides, delete everything personal |
| D14 | The map uses OpenStreetMap tiles in development only | OSM's tile policy does not suit a published app. The tile URL is a build setting |
| D15 | Material comes from the `material_ui` package | Flutter 3.50 ships it separately |
| D16 | Digits are 0-9 in Arabic too, with Jordanian month names (كانون الأول) | Students copy them beside their university number on paper forms |
| D17 | Automatic channel alerts store an Arabic and an English line; the app shows the reader's language | One post serves both languages |
| D18 | One booth pin per event | The simplest option that fits section 4 |
| D19 | Outside-event fees are in Jordanian dinars, and 0 means free | One currency is enough for the MVP |
| D20 | Interests are the event types. They only drive the "For you" filter on Home | Onboarding asks for interests, and the brief names no other use |
| D21 | The first super admin is created directly in the database | Nobody should be able to become super admin from the app |
| D22 | Staff cannot register or check in | Points belong to students |
| D23 | Check-in by hand works until one day after the event ends | Phones fail at the door; the reason is logged |
| D24 | Fake data is in its own file, `seed_demo.sql` | The hosted project must not load it |
| D25 | Fonts: Zain for titles, IBM Plex Sans Arabic for text | Zain is the university website's typeface; Plex reads better at small sizes |
| D26 | The bottom tab labels stop growing at 130% text size; everything else grows to 200% | Four tabs do not fit otherwise, and Android shows a large label on long press |
| D27 | Push uses Firebase Installation IDs (`fid`), not registration tokens | Google's documentation lists tokens as deprecated (read 2026-12-24) |
| D28 | After approval, organizers cannot change type, faculty, registration method, walk-ins, check-in distance or check-in times. The database refuses it too | These were part of what the admin approved |
| D29 | The app restarts with empty state whenever the signed-in person changes | Two students can share a phone |
| D30 | Students can edit their name, faculty and interests in the profile; the university number is fixed | A typo in a name ends up on the attendance list |
