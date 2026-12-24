# Structure

One app, three workspaces. Server rules do not change: hiding a tab is never the protection.

```mermaid
flowchart TD
  A([Sign in]) --> R{Role}
  R -->|Has a student number| S[Student]
  R -->|Staff only| D[Admin]
  S <-->|Account button, if they lead a club| C[Club]
  S <-->|Account button, if they are an admin| D
  S --> S1[Home] & S2[Map] & S3[My Events] & S4[Inbox]
  C --> C1[Today] & C2[Events] & C3[Club]
  D --> D1[Review] & D2[Events] & D3[Clubs] & D4["People, super admin only"]
```

- The app opens in the last workspace used. If the role was removed, it opens the first one allowed.
- With one role there is no switcher.
- Two clubs appear as two workspaces.

**Decision:** the brief gives only students an Inbox tab, but clubs and admins also get notifications. In those workspaces Inbox is a row in the account sheet with the unread number, and the account button shows a dot. Same name, same screen.

## Screens

Back always returns to where the person came from. If the screen was opened from a notification, Back goes to the tab named here.

### Student
| ID | Screen | One job | Main action | Reached from | Back |
|---|---|---|---|---|---|
| S1 | Home | See what is on and what is next | Next up button | Tab | Leaves the app |
| S2 | Search | Find one event or club | Open a result | Home | S1 |
| S3 | Event details | Decide and act | Register, directions or check in | Any card | Home |
| S4 | Outside event | Decide and go to the organizer's site | Open registration page | Home, Outside ASU | Home |
| S5 | Map | Find a place | Get directions | Tab, S3 | Home, or S3 |
| S6 | My Events, Upcoming | See what I joined | Open an event | Tab | Home |
| S7 | My Events, Attended | See points and finish the paper form | Copy form fields | Tab | Home |
| S8 | Check in | Scan the code | Scan | Next up, S3 | Where it was opened |
| S9 | Channel | Read updates | Open an attachment | S3, Inbox | S3 |
| S10 | Absence form details | Fill in the paper form | Copy | S3 | S3 |
| S12 | Directions | See the whole way, choose where to start | Start walking | Home, S3, S5 | Where it was opened |
| S13 | Step by step | Follow one instruction while walking | Next | S12 | S12 |
| S11 | Inbox | See what changed | Open an item | Tab | Home |

### Club
| ID | Screen | One job | Main action | Reached from | Back |
|---|---|---|---|---|---|
| C1 | Today | Run today's event | Start check-in | Tab | Leaves the app |
| C2 | Events | Find any event of the club | Create event | Tab | C1 |
| C3 | Club | Keep club details right | Edit | Tab | C1 |
| C4 | Event management | See the state of one event | Attendance | C1, C2 | C2 |
| C5 | Start check-in | Let students scan | Check in by hand | C1, C4 | C1 |
| C6 | Attendance | See who came | Export | C4 | C4 |
| C7 | Create event, 3 steps and preview | Send an event for approval | Next, then Send for approval | C2 | C2, draft saved |
| C8 | Suggest an outside event | Send a suggestion | Send for approval | C3 | C3 |

### Admin
| ID | Screen | One job | Main action | Reached from | Back |
|---|---|---|---|---|---|
| A1 | Review | See what is waiting | Open the first item | Tab | Leaves the app |
| A2 | Review one item | Decide | Approve or Reject | A1, notification | A1 |
| A3 | Events | Look up any event | Open | Tab | A1 |
| A4 | Clubs | Manage clubs and leaders | Add club | Tab | A1 |
| A5 | People | Manage faculties, admins and staff | Add | Tab | A1 |

### Everyone
| ID | Screen | One job | Reached from |
|---|---|---|---|
| E1 | Account sheet | Switch workspace, open Settings, sign out | Account button |
| E2 | Settings | Details, language, theme, notifications, privacy, about. "Your data" with Delete account is last | E1 |
| E3 | Sign in, code, first details | Get in | First start |

## Merged or removed
| Before | After |
|---|---|
| Profile | Account sheet and Settings |
| Activities, and My Events > Past | Attended |
| My Events > Waitlist | Inside Upcoming, with a label |
| Approvals and its sections | One Review list |
| Notifications in Profile | Inbox |

Events a student registered for but did not attend: shown in Attended under "Not attended", without points, so nothing disappears.

## Taps
Counted from the screen the app opens on, to the end of the task.

| Task | Before | After | Target |
|---|---|---|---|
| Student: register for an event visible on Home | 2 | 2 | 2 |
| Student: open the scanner when check-in is open | 1 (small icon) | 1 (main button) | 1 |
| Student: see points | 2 | 2 | |
| Club: open the check-in code on the day | 5 with the Profile tab | 1 | 1 |
| Admin: decide on the first item | 5 | 2: set the points, Approve | 3 or fewer |

Counted again on the finished app: all targets are met. The journey tests press the same buttons. If the admin approved something before, the points are already filled in and the decision takes 1 press.

## Links that must keep working
Notifications point to these, so they stay: `/event/:id`, `/event/:id/channel`, `/event/:id/absence`, `/external/:id`, `/admin/event/:id`, `/admin/external/:id`, `/organizer/event/:id`, `/inbox`.
Old addresses move to their new place: `/profile` to Settings, `/activities` to Attended, `/admin` to Review, `/organizer/club/:id` to that club's workspace.
Opening a link also switches to the workspace it belongs to.
