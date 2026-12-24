# Requirements

Every MVP feature from section 4 of the brief, with the criteria used to accept it. "T" is where it is tested: DB (SQL tests), API (tests against the local server), W (widget), U (unit), E (emulator).

## Sign-in and account

| ID | Story | Accepted when | T |
|---|---|---|---|
| A1 | As a student I sign in with my university number | I type digits only and see the full address; a 6-digit code arrives; the right code signs me in | API, W, E |
| A2 | As staff I sign in with my full email | Only addresses the super admin added get a code | API, W |
| A3 | As the university I keep outsiders out | Other domains, look-alike domains and letters before `@` are refused by the server, even with a direct API call | DB, API |
| A4 | As a new student I enter name and faculty once | The number is filled from the email and read-only; the server refuses changes to it | DB, W |
| A5 | I stay signed in | The session survives closing the app; signing out ends it | E |
| A6 | I can delete my account | Personal data is gone after I confirm | DB, W |

## Discover

| ID | Story | Accepted when | T |
|---|---|---|---|
| E1 | I see what is on now, today and this week | Three groups in Asia/Amman time; empty groups say so | U, W |
| E2 | I search and filter | Text, type, club, faculty and date work together; results say On campus or Outside ASU | W, API |
| E3 | I read event details | Time, place, club, faculty, points, seats left and contact are shown | W |
| E4 | One main button follows the state | Register, Get directions, Check in, Attended | U, W |

## Register

| ID | Story | Accepted when | T |
|---|---|---|---|
| R1 | I register in the app | From opening the app: event, Register = 2 taps; I get a confirmation | W, API, E |
| R2 | Seats are honest | Two students racing for the last seat: one registers, one is waitlisted | API |
| R3 | I join and leave a waitlist | When someone cancels, the first in line is registered and told | DB |
| R4 | I use a club's Google Form | The form opens; on return the app asks if I finished; Yes adds it to My Events; the screen says seats are not managed | W, DB |
| R5 | I cancel | The seat is released and I lose the channel | DB |

## Outside ASU

| ID | Story | Accepted when | T |
|---|---|---|---|
| O1 | I browse outside events separately | The switch on Home never mixes the two | W |
| O2 | I register on the official site | The site's address is shown before the browser opens; closed after the deadline | W |
| O3 | I save one | It is in My Events; reminders at 3 days and 1 day before the deadline, and 1 day before the event | DB |
| O4 | A club suggests one | Students cannot see it until an admin approves | DB |
| O5 | I report one | One report per student; the admin is told | DB |
| O6 | Admins publish directly | `https://` only; no attendance or points can exist for it | DB |

## Map and directions

| ID | Story | Accepted when | T |
|---|---|---|---|
| M1 | I see buildings, halls and booths | Tapping one opens a sheet with its details | W |
| M2 | I get walking directions | The maps app opens at the saved point; a clear message appears if there is none | U, W |
| M3 | I find the hall inside | Written steps with entrance, floor and room; photo if there is one | W |
| M4 | I refuse location | Map, pin and steps still work | W |

## Check-in, points, absence

| ID | Story | Accepted when | T |
|---|---|---|---|
| C1 | I scan a code | Valid token, open window, registered or walk-in, first time: saved with points in one transaction | DB, API, E |
| C2 | Codes can't be reused | Altered or expired tokens are refused; a second scan adds nothing | DB, API |
| C3 | The organizer can check me in by hand | A reason is required and logged | DB |
| P1 | I see my activities | Name, date, time, club, faculty, plus place and points; each can be copied | W |
| P2 | I track the paper form | I can mark and unmark "Submitted on paper"; it says this is my own note | DB, W |
| P3 | Points stay correct | Ledger is append-only; an admin fixes mistakes with a reversal and a reason | DB |
| B1 | I prepare the absence form | Only for a registered event with the label; several lectures allowed; fields in the paper's order | DB, W |
| B2 | I note that I submitted it | A date or time change clears the tick and tells me | DB |

## Channels and notifications

| ID | Story | Accepted when | T |
|---|---|---|---|
| H1 | I read organizer news | Members only; students cannot post | DB, W |
| H2 | Organizers post messages and alerts | Text, link, image or file; pin, edit (marked) and delete | DB, W |
| H3 | I mute messages | Alerts still reach me | DB |
| H4 | Changes tell me by themselves | New time, new place and cancellation post an alert | DB |
| N1 | Everything lands in the inbox | Each item opens the right screen | DB, W |
| N2 | I am reminded | One day and one hour before, once each | DB |
| N3 | I choose | Reminders and channel messages can be turned off; changes still arrive | DB |
| N4 | I am asked for permission at the right time | After the first registration, with a reason | W |

## Organizer and admin

| ID | Story | Accepted when | T |
|---|---|---|---|
| G1 | I manage my club's profile | Description, logo and contact; other clubs are refused | DB |
| G2 | I create, edit, submit and cancel events | I cannot set points or the absence label, or approve | DB |
| G3 | I place an event | Saved location, or a pin I drop for a booth | W |
| G4 | I see who registered | Name and number only, for my club's events | DB |
| G5 | I run check-in | The code refreshes every 30 seconds; a live count | API, W |
| G6 | I export attendance | CSV and a printable PDF with an empty signature column | U |
| D1 | As faculty admin I approve or reject | My faculty only; points required to approve; a reason required to reject | DB |
| D2 | I manage clubs and their leaders | One president, one deputy; the old one loses access at once | DB |
| D3 | As super admin I manage faculties, admins and staff emails | Faculty admins are refused | DB |

## For every screen

Loading, empty, error, offline and success states. Arabic and English. 200% text. 48 dp targets. 4.5:1 contrast. Status is never shown by colour alone.
