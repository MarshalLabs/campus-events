# Campus Events App: Project Brief

Working name: **Campus Events** (placeholder).
Platform: Flutter, Android first. Arabic (RTL) and English.
Read this whole file before writing code. Build phases in order (section 10), using the work mode in section 13.

## 1. The problem

Students at Applied Science Private University (ASU):

1. Don't know when or where workshops and competitions happen.
2. Don't know which club is responsible or where to register.
3. Struggle to find the booth, hall or building.
4. Attend, but their community points are not registered automatically.

These are the founder's own observations. Phase 1 must validate them with other students and clubs.

## 2. The product in one sentence

One app where a student finds a campus event, registers, walks to it, scans a QR code, and has the activity saved for their community points.

**Core loop:** Discover > Register > Navigate > Check in > Activity saved

Any feature that does not strengthen this loop is out of the MVP. The one exception is Outside ASU (section 4), which covers discovery only.

## 3. Users

| Role | Needs |
|---|---|
| Student | Find events, register, get notified, get there, prove attendance, track points |
| Club president and deputy ("organizers" in this brief) | Manage their own club: add events, see registrations, run check-in, export attendance |
| Faculty admin | Manage the clubs and events of their own faculty only: approve, set points, review records |
| Super admin | Everything a faculty admin does, for all faculties; add faculty admins; manage faculties |

A user can be both a student and an organizer.

## 4. MVP scope

### Student
- Home: happening now, today, this week
- Search; filter by type, club, faculty and date
- Outside ASU: competitions, hackathons, workshops and events outside the university
- Event details: time, place, organizing club and faculty, points, seats left, contact
- Register in the app or through an external link; cancel; join a waitlist
- Notifications for everything that needs attention, plus an in-app inbox
- Campus map with buildings, halls and temporary event booths
- Navigation: walking directions to the building or booth through the phone's maps app, then written steps to the hall
- Activity channel: messages and alerts from the organizers, for each activity the student joined
- QR check-in
- Absence form details for "Absence excused" events: saved in the app, filled in on paper by the student
- My Activities: every attended activity, its points, and whether it was submitted on paper

### Organizer (club president and deputy)
Each club has one president and one deputy. Both have the same permissions, for their own club only. They add events; the faculty admin approves them before students see them.

- Edit the club's description, logo and contact
- Create, edit, submit and cancel events
- Place an event at a saved location or drop a booth pin
- Post messages and alerts in the activity's channel
- Suggest an Outside ASU event for approval
- Registration list, live check-in screen, manual check-in with a reason
- Attendance list: export as CSV, or print as a PDF with name, university number, check-in time and an empty signature column, matching today's paper list

### Admin
There are two levels. Faculty admins see and manage only clubs of their own faculty.

| Action | Faculty admin | Super admin |
|---|---|---|
| Approve or reject events, with a reason | Own faculty | All |
| Set points and the "Absence excused" label when approving | Own faculty | All |
| Create clubs; assign or replace the president and deputy | Own faculty | All |
| Post in, or remove a post from, activity channels | Own faculty | All |
| Correct points through a reversal entry | Own faculty's events | All |
| Add Outside ASU events; approve suggestions from clubs | Own posts and own faculty's clubs | All |
| Manage faculties | No | Yes |
| Add or remove faculty admins and staff emails | No | Yes |

- A club's faculty decides which admin manages its events. Clubs with no faculty are managed by the super admin.
- After an event is published, organizers can still change its time, place, description and capacity. Changes go live at once, registered students get an alert for time or place, and the faculty admin is notified. Capacity cannot go below the number already registered.
- Admins approve events only. They do not approve registrations or absence forms.
- When a president or deputy changes, the admin replaces them. The old one loses access immediately; the club's events and history stay.
- A faculty can have more than one admin. If it has none, the super admin handles its requests.
- This limits admins only. Students see and join events from every faculty.
- For testing, one super admin account is enough, but test the faculty limits with seed admins for IT and Arts.

### Sign in
1. The student types only their university number. The app adds `@students.asu.edu.jo` and shows the full address. Staff use a "Staff sign-in" link and type their full email.
2. The app sends a 6-digit code to that email. No password to create or forget.
3. On first sign-in, they enter their name and faculty. The university number comes from the verified email and cannot be edited.
4. They stay signed in until they sign out.

Only `students.asu.edu.jo` addresses, and staff addresses the super admin has added, are accepted, and the server enforces this, not only the app. Match the full domain exactly, and accept only digits before the `@` for students. Keep the allowed domain in server configuration. Admins assign presidents and deputies; only the super admin gives admin roles. Roles are never chosen at sign-in.

### Registration
Today clubs use a Google Form. In-app registration replaces it and is the default, because seats, reminders, channels and check-in then work automatically.

If a club still wants its Google Form:
- "Register" opens the form. When the student returns, the app asks "Did you finish registering?"
- "Yes" saves the event to My Events and turns on reminders and the channel.
- The app cannot confirm the form was sent and does not manage seats or a waitlist for that event. Say so on the screen.
- These students can still check in by QR.

### Navigation
Keep this simple in the MVP: our map shows where the place is, and the phone's maps app gives the walking route.

1. The event opens on the campus map with the destination pin and, if allowed, the student's live position.
2. "Get directions" opens Google Maps (or another installed maps app) with walking directions to the building entrance or booth pin.
3. Our event page shows written steps to the hall (entrance, floor, room), with a photo where available. GPS is not accurate enough indoors for live guidance.
4. If location permission is denied, the map, pin and written steps still work.

Before the pilot, walk to every saved building and check that the route ends at the right entrance. If it does not, move the pin or improve the written steps.

### Activity channels
- Every published event has one channel. No separate setup.
- Members: students registered for the event, walk-ins after check-in, the club's organizers, and the admins who manage that club.
- Only the organizers and admins of that club can post. Students read. This keeps important news from getting lost.
- Two post types: **Message** (normal notification) and **Alert** (urgent, such as a new hall or a cancellation; highlighted in the app).
- A post can include text, a link, an image or a file. Posts can be pinned, edited (marked "Edited") or deleted.
- Students can mute messages. Alerts still notify them, unless notifications are off on the phone.
- Changing an event's time or place, or cancelling it, posts an alert automatically.
- A student who cancels their registration loses access to the channel.

### Outside ASU
A list of events and competitions run by other organizations. The app helps students find them and not miss the deadline. It does not run them.

- **Where:** Home has a switch at the top: **On campus | Outside ASU**. The two are never mixed in one list. Search covers both and labels each result.
- **Card:** title, type, organizer, date, place or "Online", and days left to register.
- **Details:** description, organizer, dates, registration deadline, city and place, fee, who can join, team size, and the official link.
- **Main button:** "Register on official site", which opens the browser and shows the site's address first. The app does not collect registration data for it.
- **Save:** a saved event appears in My Events, with reminders 3 days and 1 day before the registration deadline and 1 day before the event.
- **Filters:** competition, hackathon, workshop, conference; free or paid; in person or online; field.
- **Directions:** opens the phone's maps app when the event has a place.
- After the deadline the button becomes "Registration closed". After the event ends it leaves the list but stays in the student's saved history.

Who adds them: faculty admins and the super admin publish directly. A club president or deputy can suggest one, and their faculty admin approves it. Every event is visible to all faculties.

Before publishing, the admin checks that the organizer is real and the link is the official one. The details screen says "Organized outside ASU. The university does not manage registration." Students can report a wrong or suspicious listing.

Not included: QR check-in, channels, seats, community points or the "Absence excused" label.

### Absence form details
Works like points: the app saves the information, and the student fills in the university's paper form. The app does not approve anything.

1. On an event marked "Absence excused", a registered student can open "Absence form details".
2. The app fills in what it knows: the reason (event name and club), date and time. The student adds the course name, course number and doctor's name.
3. The details are saved and shown in the paper form's order, ready to copy.
4. **Before the event,** the student fills in the paper form, the doctor signs it, and the student submits it to the secretary. They tick "Form submitted" in the app.

- "Form submitted" is the student's own note. The screen says the absence is excused only when the university accepts the signed form.
- A student with more than one lecture during the event can save details for each.
- If the event's date or time changes, the tick is cleared and the student is told the form may need to be redone.
- Events without the label do not show this option.

### Notifications

| Who | When |
|---|---|
| Student | Registration confirmed; seat available from the waitlist |
| Student | One day and one hour before the event |
| Student | Time or place changed; event cancelled |
| Student | New channel message or alert |
| Student | Saved Outside ASU event: deadline or event is near, or details changed |
| Organizer | Event or suggestion approved or rejected |
| Admin of that faculty | New event or Outside ASU suggestion waiting, or a listing was reported; reminder if undecided one day before the event |

- Every notification opens the exact screen it is about.
- All are saved in the in-app inbox, so nothing is lost if push is off or fails.
- Ask for notification permission after the first registration, with the reason, not when the app first opens.
- Students can turn off reminders and channel messages. Changes and cancellations always reach the inbox.

### Privacy
- Collect only what the app uses: name, university number, faculty, registrations, attendance and the details the student types.
- Organizers see the name and university number only of students registered for their own events.
- Include a privacy policy in Arabic and English, linked from sign-in and Profile.
- Students can delete their account from Profile. This removes their personal data. Whether attendance must be kept for the university is decided with it before the pilot.

### Not in the MVP
Absence approval or proof inside the app, replacing the signed attendance list, in-app route guidance and a location editor (Version 2), student replies and private chat, social feed, live indoor positioning (a moving dot inside buildings), payments, certificates, leaderboards, AI recommendations, iOS release.

## 5. Community points

The app does not write to the university's official points system yet. Build in two stages:

- **Stage A (MVP, paper):** the app saves every activity the student attended. The student uses that record to fill in the university's paper form.
- **Stage B (automatic, after the MVP):** when the university is ready, it gives us an API and the app sends the points automatically. The goal is no paper at all: the form and the "Submitted on paper" step are removed.

### Stage A flow
1. The student checks in at the event and the activity is saved.
2. My Activities lists each one with the paper form's fields: activity name, date, time, organizing club and organizing faculty. Place and points are shown separately, because the form does not ask for them.
3. The student copies the details onto the paper form and hands it in.
4. The student marks the activity as "Submitted on paper", so they know what is left.

Status shown to the student: `Not submitted > Submitted on paper`. Stage B adds `Sent to university` and `Confirmed`.

"Submitted on paper" is the student's own note, not university approval. Label points "Recorded in app", never "Official".

Keep submission behind a `PointsSubmitter` interface: paper now, API later. Stage B then does not change the rest of the app. Do not build or guess the API before the university provides its documentation.

### Check-in rules
In the MVP, QR check-in saves the activity in the app. The signed paper list stays the university's official record.

1. The organizer screen shows a QR code that refreshes every 30 seconds.
2. The token is signed by the server and contains the event ID and expiry.
3. The server checks: valid token, open check-in window, student is registered in the app or marked as registered through the external form (or event allows walk-ins), not already checked in.
4. Attendance and points are written in one transaction.
5. Fallback when a camera or connection fails: manual check-in by the organizer, with a logged reason.

A rotating code makes sharing a screenshot harder; it does not make cheating impossible. Location checking is optional per event, because GPS is unreliable indoors. Location is used only during navigation and optional check-in, and is never stored.

## 6. UX requirements

### Main navigation (4 tabs)
Home | Map | My Events | Profile (points live here)

Organizer and admin tools open from Profile, for users with those roles.

### Key screens
1. Sign in and onboarding (language, faculty, interests)
2. Home
3. Search and filters
4. Event details
5. Registration confirmation
6. Map, with a bottom sheet for the selected place and a "Get directions" button
7. My Events: upcoming, past, waitlisted, with unread channel counts
8. Scan and check-in result
9. My Activities (points record and paper form details)
10. Organizer: event list, event form, live check-in
11. Admin: approval queue, clubs and organizers; super admin also has faculties and admins
12. Activity channel, with a post composer for organizers and admins
13. Notification inbox and settings
14. Absence form details
15. Outside ASU: list, details, and add or suggest form

### Rules
- From opening the app to registering for a visible event: 3 taps or fewer.
- One primary action per screen. On event details it changes with state: Register > Get directions > Check in > Attended.
- Every event card shows title, time, place, club and points.
- Design loading, empty, error, offline and success states for every screen.
- Error messages say what happened and what to do next.
- Meet WCAG 2.2 AA contrast (4.5:1 for normal text). Touch targets are at least 48x48 dp.
- Support text scaling to 200% and screen reader labels. Never use colour alone to show status.
- Design Arabic first, then mirror to English. Dates and numbers follow the locale.
- Use design tokens for colour, type, spacing and radius. No hard-coded values in widgets.
- Light and dark themes.

Design the screens yourself, following these rules, and build the design system first. Write it in `docs/DESIGN.md`. It must look designed for ASU, not like default Material widgets. If the founder later provides Figma screens, those replace yours.

### Branding
- Show the university's name and logo on the splash, sign-in and About screens. Build the colour tokens around the university's colours.
- Use the official logo file from the university. Do not redraw, recolour or stretch it.
- Keep the name, logo and brand colours in one configuration place, so they can be changed without touching screens. Use a placeholder logo until the official file is added.
- Until the university approves the app, the About and sign-in screens say "Student project, pilot version".

## 7. Architecture

| Area | Choice |
|---|---|
| App | Flutter, Dart |
| State | Riverpod |
| Navigation | go_router |
| Backend | Supabase: PostgreSQL, Auth, Storage, Edge Functions |
| Sign-in | Supabase Auth email code, sent through our own SMTP provider |
| Push | Firebase Cloud Messaging |
| Directions | url_launcher, opening the phone's maps app |
| Live channel updates | Supabase Realtime |
| Map | flutter_map, with a tile provider whose terms allow app use |
| QR scanning | mobile_scanner |
| Localization | Flutter gen-l10n (ARB files) |

Check current stable versions and compatibility before adding packages.

### Feature-first clean architecture

```
lib/
  core/            theme, tokens, router, errors, shared widgets
  l10n/
  features/
    auth/
    events/
    registration/
    external_events/
    campus_map/      map, places and directions
    channels/
    check_in/
    points/
    absence/
    notifications/
    organizer/
    admin/
      data/          DTOs, data sources, repository implementations
      domain/        entities, repository interfaces, use cases
      presentation/  screens, widgets, providers
supabase/
  migrations/
  functions/
  seed.sql
test/
integration_test/
docs/
```

Every feature uses the same data, domain and presentation folders.

- Presentation depends on domain. Data implements domain. Domain imports neither Flutter nor Supabase.
- Add a use case only when there is real business logic, not to forward a single call.
- Points, capacity and permissions are enforced on the server, never only in the app.

## 8. Database (PostgreSQL)

All tables have a `uuid` primary key and `created_at` unless noted. Store times as `timestamptz`; display in Asia/Amman.

| Table | Main columns |
|---|---|
| faculties | name_ar, name_en |
| profiles | id (= auth user), student_number (unique, set by the server from the email; empty for staff), full_name, faculty_id, locale |
| staff_allowlist | email (unique), added_by |
| user_roles | user_id, role (faculty_admin, super_admin), faculty_id (required for faculty_admin, empty for super_admin); unique (user_id, role, faculty_id) |
| clubs | faculty_id (optional), name_ar, name_en, description, logo_url, contact, is_active |
| club_members | club_id, user_id, role (president, deputy); unique (club_id, user_id), unique (club_id, role) |
| locations | name_ar, name_en, type (building, hall, outdoor), parent_id, floor, lat, lng, directions_ar, directions_en, photo_url |
| events | club_id, faculty_id (organizing faculty; defaults to the club's), location_id, title_ar, title_en, description_ar, description_en, type, status, starts_at, ends_at, check_in_opens_at, check_in_closes_at, capacity, points, registration_url, allows_walk_ins, excuses_absence (default false), cover_url |
| event_booths | event_id, name, lat, lng, description |
| registrations | event_id, user_id, source (app, external), status (registered, waitlisted, cancelled); unique (event_id, user_id) |
| channel_posts | event_id, author_id, kind (message, alert), body, link_url, attachment_url, is_pinned, edited_at, deleted_at |
| channel_member_state | event_id, user_id, last_read_at, is_muted; unique (event_id, user_id) |
| attendance | event_id, user_id, method (qr, manual), checked_in_at, recorded_by, reason; unique (event_id, user_id) |
| points_ledger | user_id, attendance_id, kind (award, reversal), amount, reason, created_by; unique (attendance_id, kind) |
| points_submissions | user_id, attendance_id (unique), method (paper, api), status (submitted, sent, confirmed), submitted_at, external_ref |
| external_events | title_ar, title_en, description_ar, description_en, type, field, organizer_name, starts_at, ends_at, registration_deadline, is_online, city, place, lat, lng, fee, eligibility, team_size, official_url (unique), cover_url, status (pending, published, rejected, removed), suggested_by_club_id (optional), created_by, approved_by |
| saved_external_events | user_id, external_event_id; unique pair |
| external_event_reports | external_event_id, user_id, reason, resolved_at; unique (external_event_id, user_id) |
| absence_forms | user_id, event_id, course_name, course_number, doctor_name, form_submitted_at; unique (user_id, event_id, course_number) |
| notifications | user_id, type, title, body, target_type, target_id, read_at |
| notification_settings | user_id (unique), reminders_on, channel_messages_on |
| device_tokens | user_id, token (unique), platform |
| audit_log | actor_id, action, entity_type, entity_id, details |

Event status: `draft > pending > published > completed`, plus `rejected` and `cancelled`.

### Rules
- Row Level Security on every table. Students read published events and only their own registrations, attendance and points. Organizers manage only their club's data. Faculty admins manage only clubs where `clubs.faculty_id` is their faculty, and everything under those clubs. The super admin manages all.
- In these rules, "admin" means an admin allowed to manage that club. Check it with one shared database function, `can_manage_club(club_id)`, not repeated conditions.
- `events.faculty_id` is only for display and the paper form. It never decides who may approve, because organizers can edit it. Only the super admin can change `clubs.faculty_id`.
- Channel posts are readable only by that event's members. Only the club's organizers and admins can insert, edit or delete them. The same access applies to attachments.
- Students can never write to `attendance` or `points_ledger` directly.
- A student can mark only their own attendance as submitted on paper. Only the server can set `api`, `sent` or `confirmed`.
- Outside ASU events use their own table, because they have no club, seats, check-in or points. Only admins can publish them. A faculty admin can edit their own posts and suggestions from their faculty's clubs. `official_url` must start with `https://`.
- `absence_forms` can be read and changed only by the student who owns them, and only for a registered event with `excuses_absence`.
- `points_ledger` is append-only. The total is the sum of its entries and is never stored on the profile.
- `register_for_event` locks the event row, so two students cannot take the last seat.
- Cancelling a registration promotes the first waitlisted student.
- Only admins can set or change `events.points`. Organizers see the value but cannot edit it. It is required before publishing (0 is allowed) and locked once check-in opens.
- Only admins can set `events.excuses_absence`. It shows the label and allows absence form details for that event.
- An event cannot be published without a club and an organizing faculty, because the paper form needs both.
- Constraints: `ends_at > starts_at`, `capacity > 0` when set, `points >= 0`.
- Index `events(status, starts_at)` and all foreign keys used in lists.
- Schema changes only through migration files.

## 9. Testing

Test during every phase, then run full system testing at the end.

| Level | Covers |
|---|---|
| Unit | Use cases, event state, mapping |
| Database | RLS for each role, last-seat race, duplicate check-in, points rules |
| Widget | Key screens in Arabic and English, all states, 200% text |
| Integration | Register > check in > activity saved > marked as submitted; create > approve > publish |
| Usability | 5 or more students and 2 organizers, on the prototype and again on the app |
| Acceptance | One real event, run with one club |

Must-pass cases:
- An email that is not a student address or on the staff list cannot create an account, even by calling the API directly.
- A student cannot change their university number.
- A user cannot give themselves the president, deputy or admin role, and a president cannot assign a deputy.
- A president or deputy cannot approve their own event.
- A replaced president or deputy can no longer manage the club.
- An IT admin cannot see drafts of, approve or edit an Arts club's event, set its points or post in its channel.
- A faculty admin cannot create another admin or move a club to another faculty.
- Expired or altered QR token is rejected.
- A second scan does not add points twice.
- A student cannot read another student's points.
- An organizer cannot edit another club's event.
- An organizer cannot set or change an event's points.
- Cancelling an event notifies everyone registered.
- A student cannot post in a channel, or read the channel of an event they have not joined.
- Absence form details cannot be saved for an event without the "Absence excused" label, and no other student, organizer or admin can read them.
- A club suggestion for Outside ASU is not visible to students until an admin approves it.
- An Outside ASU event never creates attendance or points.
- An alert reaches a student who muted the channel.
- "Get directions" opens the correct place, and shows a clear message if no maps app is installed.

## 10. SDLC plan

Work iteratively. Do not start a phase until the previous one meets its exit condition. Steps marked "Needs founder" do not block building, but all must be done before the pilot.

| Phase | Output | Exit condition |
|---|---|---|
| 1. Discovery | Interviews with 5 to 8 students and 2 to 3 clubs; map of today's paper process | Interview material ready; assumptions listed. Real interviews can follow while building continues |
| 2. Requirements | User stories with acceptance criteria, in docs/ | Every MVP feature has a story and criteria |
| 3. Design | User flows, screen list, design system, key screens built with sample data | All key screens exist in Arabic and English, all states; usability test script ready |
| 4. Foundation | Project setup, tokens, routing, l10n, schema, RLS, seed data, CI | App runs, RLS tests pass, a sign-in code arrives in the local inbox. A real university inbox is checked before the pilot |
| 5. Discover and register | Auth, home, search, details, registration | Student can register end to end |
| 6. Organizer, admin and Outside ASU | Event form, approval, registration list, Outside ASU section | A club event and an outside event can be published |
| 7. Map and navigation | 3 to 5 buildings, booth pins, directions, hall steps | Directions open correctly for every saved place; on-campus check listed for the founder |
| 8. Check-in and points | Rotating QR, attendance, ledger, My Activities, paper status, absence form details | Must-pass cases for check-in, points and absence pass |
| 9. Channels, notifications and polish | Activity channels, push, offline cache, accessibility | Alerts reach registered students; accessibility check passes |
| 10. System test and pilot | Full regression and a release-ready Android build, then one real event | All must-pass cases pass before the pilot; success measures reviewed after it |

## 11. Success measures for the pilot

These are starting targets to adjust after discovery:
- 80% of test participants find and register for an event without help.
- 90% of attendees check in by QR without manual help.
- 90% of navigation test participants reach the correct place without asking anyone.
- Median check-in takes under 10 seconds.
- 100% of attendance records match the club's own list after review.

## 12. Open decisions

- [x] Paper form fields: activity name, date, time, organizing club, organizing faculty.
- [x] The admin sets each event's points value.
- [ ] Which university office owns community points and would provide the API later? **Not known yet.** Does not block the MVP: the university uses paper today, so we keep that process as it is. Needed before Stage B, which replaces the paper completely.
- [x] The university already excuses absence for some activities, not all. The admin marks which ones.
- [x] Absence process today: the student fills in a paper form (reason, date, course name, course number, doctor's name) before the event, the doctor signs it, and the student submits it to the secretary. The app saves the details; the paper, signature and submission stay as they are.
- [x] Attendance and registration today: students register before the event with a Google Form, then write their name, university number and signature on a paper list at the event. In the MVP, the app replaces the Google Form. The signed list stays, and QR check-in runs next to it.
- [x] Students sign in with their university email.
- [x] Student email format: `<university number>@students.asu.edu.jo`.
- [ ] Which email domain do staff use? Needed only if the admin is a staff member.
- [x] The admin approves events and creates clubs. Each club has a president and a deputy who add its events.
- [x] Testing uses one test super admin account, added directly in the database. If the university approves the app, each faculty gets its own admin (IT manages IT clubs and events, Arts manages Arts, and so on).
- [ ] Who will be the super admin at the university, and who manages clubs that belong to no faculty? The brief assumes the super admin does both.
- [x] For the MVP, the founder collects 3 to 5 buildings with the most events: entrance pin, halls, written steps and a photo. They are stored as seed data. Long-term ownership is decided after the pilot.
- [ ] Does the university give community points or an absence excuse for outside competitions? The brief assumes no.
- [x] The app must carry the university's name and logo.
- [ ] Get the university's written permission for the name and logo before the app is shared outside the test team or published.

For open items, use the brief's assumption or seed data and continue.

## 13. Instructions for Claude Code

### Work mode: autonomous
The founder wants you to do the whole MVP, phases 1 to 10, without waiting for approval between phases. Make sensible decisions, record them, and continue.

1. Read this brief, then create `docs/PLAN.md` and `docs/PROGRESS.md`. Update PROGRESS after every phase so a new session can continue from it.
2. When something is unclear, choose the simplest option that fits this brief and write it in `docs/ASSUMPTIONS.md`. Do not stop to ask.
3. Search the web when you need current facts: package versions, official documentation, and public information about the university.
4. Work in small commits. Finish and test one phase before starting the next.
5. Write tests with each feature. Run `flutter analyze` and `flutter test` before calling a phase done. Never skip or weaken a test to make it pass.
6. Report honestly. If something is not built, not tested or fails, say so in PROGRESS.
7. Do not build anything from section 14 (Version 2). Do not add features outside this brief.
8. Never commit secrets. The Supabase service role key must never be in the app.
9. Use fake student data only.

### Work that needs people
Do not invent results for these. Prepare the material, mark the step "Needs founder" in PROGRESS, and continue building.

| Step | You prepare | The founder does |
|---|---|---|
| Interviews | Questions in Arabic and a results template | Talks to students and clubs |
| Usability tests | Test script and tasks | Runs the tests |
| Campus locations | Seed file with public coordinates, each marked "unverified" | Checks them on campus, adds hall steps and photos |
| University permission | Short request letter in Arabic | Sends it |
| Online accounts (Supabase, Firebase, email sending, map tiles) | Step-by-step setup guide and `.env.example` | Creates the accounts and enters the keys |
| Pilot | Checklist | Runs the event |

Until the accounts exist, use the local Supabase stack, its local email inbox for sign-in codes, and a local stand-in for push notifications.

### Stop and ask only for
- Spending money or creating an online account.
- Publishing the app, or sending anything to real people.
- Deleting files outside this project, or installing system software that needs the administrator password.

### University facts to look up
University: **Applied Science Private University (ASU), Amman, Jordan** (جامعة العلوم التطبيقية الخاصة). Do not confuse it with other universities called ASU, such as Arizona State or Ain Shams.

Use the university's official website first, and note the source and date in `docs/UNIVERSITY.md`: faculty names in Arabic and English, club names, brand colours, campus address and public building locations. Do not collect names or contact details of students or staff. If a fact is not found, leave it marked "unverified" instead of guessing.

## 14. Version 2 (do not build yet)

Start only after the MVP pilot succeeds and the university agrees.

### Replace the signed attendance list
Run one event with QR check-in and the signed list together, compare them, and present the result to the university. If approved, QR check-in becomes the official record.

### In-app campus navigation
Build only if the pilot shows that the phone's maps app is not good enough on campus.
- Walking routes inside the app, calculated from our own campus path data, so they work offline.
- Live distance and time, rerouting, and a step-free option.
- A screen for the super admin to manage locations and paths.

| Table | Main columns |
|---|---|
| path_nodes | lat, lng, location_id (set when the node is a building entrance) |
| path_edges | from_node_id, to_node_id, distance_m, has_stairs, is_active |

### Paperless absence
Like points, the absence form can become automatic later if the university agrees and provides a way to connect. Do not design or build this now. Anything that proves attendance to a doctor must be checked on our server, never from the student's screen, because screenshots can be edited.
