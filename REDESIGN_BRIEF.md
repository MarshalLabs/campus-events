# Campus Events: Redesign Brief

The app works. This brief changes how it looks, how it is organised and how easy it is to use. It replaces section 6 (UX requirements) of PROJECT_BRIEF.md and all of docs/DESIGN.md. Everything else in PROJECT_BRIEF.md still applies: roles, permissions, points, check-in, privacy and testing.

1. The goal

The founder's feedback: the app looks like it was made in 2010, the logo is bad, and every type of user gets the same layout.

After the redesign:

It looks modern, calm and minimal.
Students, club leaders and admins each open a workspace made for their job.
People find things where they expect them, with no duplicates.
It meets WCAG 2.2 AA, checked by tests and by using it with TalkBack.
2. What is wrong now

Found in docs/screens/ and the code on 24 December 2026. Fix every item.

Look
Home has a heavy blue block holding the date, search box, tabs and icons.
Dark mode is navy on navy on navy. The surfaces are hard to tell apart.
Almost everything has an outline: search, filters, panels, buttons, inputs, cards.
An event has a time rail, a dot, two icon rows and up to four coloured chips. Nothing stands out.
Event details is a long list of icon rows with the same weight. Date and place look as important as the email.
There is no motion at all. Screens just switch.
Many screens are a title, two items and a large empty area.
Organisation
Notifications can be opened from Home and from Profile, and its settings are a third place.
"My Events" is a tab, but "Activities" (events attended, with points) is hidden inside Profile. The names are too similar.
A club leader needs four taps to reach live check-in: Profile, club, event, Live check-in. This is their most urgent task.
Admin work is hidden in Profile, with no count of what is waiting.
Staff who never attend events still get student tabs.
"Suggest an outside event" is the first thing on the club screen, above today's events.
"Create event" is one long page with every field.
"Delete account" is directly under "Sign out".
Details
User-written Arabic appears inside English lines with an English comma, for example the booth name before the hall.
Map labels overlap when places are close.
Bottom tab labels stop growing at 1.3x and map labels at 1.2x.
3. Use the skills

Before each step, check which skills are available and load the ones that match. Record in docs/redesign/SKILLS_USED.md which skill was used, for what, and what changed because of it. If a skill is not installed, say so and follow this brief. Never claim to have used a skill that did not load.

Step    Skill, if available
Study good apps    design-research, research-synthesis (design-superskills)
First screen directions    design-first-draft (design-superskills), frontend-design
Navigation and flows    ia-user-flows
Look, hierarchy, spacing    ui-visual-principles, laws-of-ux-ethics
Colours, type, components    design-system-tokens, design:design-system
Accessibility and Arabic    accessibility-localization, design:accessibility-review
Words in the app    ux-writing, design:ux-copy
Final check    usability-testing-evaluation, design:design-critique

design-superskills helps with research, first drafts and handoff. It does not polish the final Flutter screens or check accessibility, so it is not enough alone. When skills disagree, this brief wins, then accessibility, then the simpler option.

For research, look at 5 to 8 current apps for events, calendars and tickets. Learn from their patterns. Do not copy their screens, icons or artwork.

4. Visual direction

Quiet by default, loud only for "now". Space and type create order, not boxes.

Rules
One main thing per screen. Everything else is clearly quieter.
Separate with space first, then a soft background. Use a line only when both fail. Inputs keep a visible border.
No solid colour header blocks. The page background continues to the top.
One blue for actions. Gold only for something happening now. Green, amber and red only for status.
At most one status label on an event card. Priority: Cancelled, Happening now, Checked in, Waitlisted, Full, Registered. Points and "Absence excused" become quiet text.
Icons only when they help someone recognise something faster. Not one for every row.
Real cover images where a club added one. If there is none, use a clean text layout, not a stock picture or decorative pattern.
No gradients, glass effects, glows, heavy shadows or emoji.
Starting tokens

Adjust if testing shows better values, but keep the contrast rules.

Role    Light    Dark
Background    #FFFFFF    #0E0F12
Subtle surface    #F4F5F7    #17191E
Raised surface    #FFFFFF    #1F2228
Text    #14171F    #F2F3F5
Quiet text    #5A6170    #A3A9B5
Action    #25427A    #A9C1F0
Text on action    #FFFFFF    #10203F
Control border    #808795    #7A8190
Happening now (dark text on it)    #E7A33C    #F0B557
Type: keep Zain for titles and IBM Plex Sans Arabic for text. Use fewer sizes with clearer steps: 32, 24, 18, 16, 14. Nothing below 14 except tab labels (12). Check Arabic line height so marks are never cut.
Space: 4, 8, 12, 16, 24, 32, 48. Page margin 20. More space between groups than inside them.
Corners: 12 for controls, 20 for cards and sheets, full for small labels.
Theme: follows the phone, with a Light / Dark / System choice in Settings.
Motion: 150 to 250 ms, only to show where something came from or that it worked: card to details, registration confirmed, check-in success. Turn it off when the phone's "remove animations" setting is on.
Loading: quiet placeholders shaped like the content.
5. The logo

Two different things. Do not mix them.

University logo. The brief requires the official one. Never redraw, trace, recolour or imitate it. The founder will add the official file to assets/brand/. Until then, show the university's name as clean text. Remove logo_placeholder.png from every screen.

Campus Events app icon. Design this one. It must not look like the university's logo or suggest it is official.

The current one is a generic white map pin in a blue square with cut gold edges. Do not improve it. Start again.
One simple idea about gathering, a doorway, a campus path or time. Avoid the usual pin, calendar, graduation cap, book and letter in a square.
Flat, at most two colours, built on a grid as SVG. Readable at 24 px and in one colour. No text inside.
Make three clearly different ideas. Show each at 512, 48 and 24 px, on light and dark, in one colour, and in Android's round and square masks.
After the founder chooses, create the Android adaptive icon, themed icon, notification icon and splash.
6. Information architecture

One app, three workspaces. A person sees only the workspaces their role allows. Hiding a workspace is never the security: server rules stay as they are.

Switching
The account button at the top of the main screen opens a sheet: name, workspaces, settings, sign out.
One tap switches, for example "Student" to "Cybersecurity Club". The app remembers the last workspace used.
The name of the current workspace is always visible. Do not rely on colour alone.
Someone with only one role never sees a switcher.
Staff with no student number open directly in Admin and have no student workspace.
A notification opens the right screen in the right workspace.
Student: "What's on, and where do I go?"
Tab    Contains
Home    Next up, then events by day. Search. Switch: On campus / Outside ASU
Map    Buildings, booths, events now. Can switch to a list
My Events    Upcoming (with waitlisted and saved outside events) and Attended (points, paper form details)
Inbox    Notifications and channel posts
Next up is one card for the student's nearest registered event. Its button changes: Get directions, then Check in once check-in opens. This is the main way to scan.
A simple row of days lets students jump to a date.
"Activities" is no longer separate. It becomes Attended.
Profile is no longer a tab. Details, language, theme, notifications and privacy move to Settings, opened from the account button.
"Delete account" goes at the bottom of Settings, inside "Your data", away from Sign out.
Club: "Is my event ready, and who is here?"
Tab    Contains
Today    Today's event with a large Start check-in button and live count. Then what needs attention: rejected, waiting, drafts
Events    Upcoming, waiting, drafts, past. Create event
Club    Description, logo, contact, outside events suggested
Live check-in is one tap after opening the workspace on the day.
Live check-in screen: the code as large as possible, a large count, "Check in by hand", and nothing else.
Event management is one screen: registered and checked-in numbers, then Attendance, Channel, Edit. Cancel is separate, at the end.
Create event has three short steps: What (titles, type, description, cover), When and where, Registration. Save a draft automatically. Show a preview before sending.
Someone who leads two clubs can switch between them.
Admin: "What needs my decision?"
Tab    Faculty admin    Super admin
Review    Events, outside suggestions and reports for their faculty    All faculties, with a filter
Events    Published and past events of their faculty    All
Clubs    Their clubs, president and deputy    All
People    Not shown    Faculties, admins, staff who can sign in
Review is one list, oldest or most urgent first, with a count on the tab.
One review screen shows all a decision needs: Arabic and English, time, place, clash warnings and points. Approve and Reject stay at the bottom.
After a decision, go to the next item. Rejecting needs a reason, with common reasons to pick from.
Admin screens can show more information at once than student screens, but use the same components.
On tablets, show the list and the selected item side by side.
"Remove staff" asks for confirmation and names the person.
Naming

Use one name for one thing everywhere, in both languages. Write the list in docs/redesign/NAMES.md before changing screens. Titles match the button that opened them.

Every screen

For each screen, write: its one main job, its main action, how people reach it, and where Back goes. If two screens have the same job, merge them.

7. Key student screens

Event card: title first and largest. Then one line: time and place. Then the club in quiet text. One status label at most. The whole card is one button.

Event details, in this order:

Cover, if there is one, then title and club.
When and where together, with a small map or "Show on map".
A short line: seats left, points, absence excused.
For registered students: channel and absence form details.
Description, hall steps, contact.

One main button stays at the bottom, as now.

Check-in: opens straight to the camera. Success is clear at a glance, with the event name, points and a vibration. Every failure says what to do next.

Attended: total points, then activities. Those not yet submitted on paper come first. Opening one shows the paper form fields, each with Copy.

Empty screens: say what will appear and give one useful action.

8. Accessibility

Target: WCAG 2.2 AA. Tests alone cannot prove this, so do both parts.

Must be true
Text contrast is at least 4.5:1. Icons, input borders and focus rings are at least 3:1, in both themes.
Touch targets are at least 48 dp, with 8 dp between them.
Every screen works at 200% text with nothing cut or overlapping. Tab labels may stop growing only if a long press shows the name large.
Everything has a spoken name, role and state. Decorative images are silent. Headings are marked as headings.
TalkBack order matches the visual order, in Arabic and in English.
After a sheet or dialog opens or closes, focus goes to a sensible place.
Loading, success and errors are announced once.
Colour is never the only signal. Check with colour-blind simulation.
A visible focus ring for keyboard and switch users. Everything works without dragging or gestures.
The map always has a list with the same places and actions.
Errors sit next to the field, say what is wrong and how to fix it, and keep what was typed.
"Remove animations" is respected.
The live check-in count does not interrupt TalkBack for every student. Announce it at most every 30 seconds or on request.
Arabic and English
Design Arabic first. Mirror layout and arrows; do not mirror clocks, the QR code or phone numbers.
User text written in the other language keeps its own direction and punctuation. Test mixed lines.
Numbers, dates and plurals are correct in both.
Simple, friendly words. Buttons start with a verb. No text in capitals.
How to check
Extend the automatic tests to every new screen, both languages, both themes and 200% text. Add tests for heading marks, focus order and reduced motion.
Use the emulator with TalkBack for the main task of each role. Write what was heard in docs/redesign/ACCESSIBILITY.md.
List what still needs a real person. Do not call the app "fully accessible" until someone who uses TalkBack has tried it.
9. How to work

Work in a new git branch called redesign. Do not merge or push unless the founder asks.

Step    Do    Done when
1. Baseline    Run all tests, save the current screenshots    Results written down
2. Research    Study apps, list patterns to use and avoid    docs/redesign/RESEARCH.md
3. Structure    Sitemap per role, names, flows, tap counts    docs/redesign/IA.md
4. Directions    Three different directions, plus the three app icons    Shown to the founder
Stop    The founder chooses a direction and an icon    He answers
5. System    Tokens, type and components in Flutter    Component screenshots pass contrast
6. Student    All student screens    Tests pass, screenshots reviewed
7. Club    All club screens    Tests pass, screenshots reviewed
8. Admin    All admin screens    Tests pass, screenshots reviewed
9. Check    Accessibility, wording, heuristic review, before and after images    Problems fixed or listed

For step 4, each direction shows the same five screens with realistic Arabic content: Home, Event details, Club Today, Admin Review and Attended. The directions must differ in layout and hierarchy, not only in colour. All follow section 4. Put them on one page the founder can open, and recommend one with a reason.

This is the only planned stop. After the choice, continue to the end without waiting.

Keep safe
Do not change permissions, points or check-in rules. The database tests and API attack tests must pass unchanged.
Update screen tests when a screen moves, but keep what they prove. Never delete one to make the build pass.
Keep existing links working, so old notifications still open.
The database should not need changes. If one is truly needed, add a new migration and explain why.
Remove old screens, styles and text that are no longer used.
Add a package only when Flutter cannot do the job well.
Look at your own work

After each screen, open its screenshot and ask:

Is the main thing obvious in 3 seconds?
What can be removed?
Does it look like a default template?
Does it still work in Arabic, dark mode and 200% text?

Fix it before moving on. Say honestly in docs/PROGRESS.md what was not checked.

10. Finished when
[ ] Every item in section 2 is fixed, with a before and after image.
[ ] Student: registering for an event visible on Home takes 2 taps.
[ ] Student: when check-in is open, the scanner is 1 tap from Home.
[ ] Club: live check-in is 1 tap on the day of the event.
[ ] Admin: the first item to review is visible on opening, and a decision takes 3 taps or fewer.
[ ] No feature or setting is reachable under two different names.
[ ] No role sees a tab it cannot use.
[ ] All tests pass, and flutter analyze shows no problems.
[ ] TalkBack was tried for each role, and the results are written down.
[ ] The university's logo is the official file, or its name as text.
