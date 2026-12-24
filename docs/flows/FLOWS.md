# User flows

## Student: discover to saved activity

```mermaid
flowchart TD
  A([Open app]) --> B{Signed in?}
  B -- no --> C(Sign in) --> D(Code) --> E(Onboarding) --> H(Home)
  B -- yes --> H
  D -. wrong or expired .-> D
  H --> S(Search) --> V(Event details)
  H --> V
  V --> K{Main button}
  K -- seats left --> R(Confirmation)
  K -- full --> W(On the waitlist) -- seat opens --> R
  K -- Google Form --> G[Browser] --> Q{Finished registering?}
  Q -- yes --> R
  Q -- not yet --> V
  R --> N(My Events) --> M(Directions, then hall steps) --> X(Scan)
  X --> Z(Checked in) --> P(My Activities) --> F([Copy to the paper form])
  X -. expired, too early, too far .-> X
  X -. camera or connection fails .-> O[Organizer checks in by hand] --> P
```

Taps from Home to registered: **2** (card, Register). From a search: 3 plus typing.

## Club event

```mermaid
flowchart TD
  A([Profile, club tools]) --> B(Event form) --> C{Send or save?}
  C -- draft --> B
  C -- send --> D(Waiting) --> E{Faculty admin}
  E -- reject, with reason --> B
  E -- approve: points, absence label --> F(Published)
  F -- time or place changes --> G[Alert to channel and inbox] --> F
  F --> H(Live check-in) --> I(Roster) --> J([CSV or PDF])
  F -- cancel --> K([Everyone registered is told])
```

An admin cannot approve an event they created themselves.

## Outside ASU

```mermaid
flowchart TD
  A([Club suggests]) --> B(Waiting) --> C{Admin checks organizer and link}
  D([Admin adds]) --> P(Published)
  C -- approve --> P
  C -- reject, with reason --> A
  P --> S(Student saves) --> R[Reminder 1 day before the deadline]
  P --> O(Site address shown) --> W([Browser])
  P --> T(Student reports) --> C2{Admin} -- keep --> P
  C2 -- remove --> X([Gone])
```
