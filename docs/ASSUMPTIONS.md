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
