# Today's paper process

From the founder's answers in the brief. Interviews still need to confirm it.

```mermaid
flowchart TD
  A([Club plans an event]) --> B[Club shares a Google Form]
  B --> C[Student fills in the form]
  C --> D{Lecture at the same time?}
  D -- Yes, and the event excuses absence --> E[Student fills in the paper absence form]
  E --> F[Doctor signs]
  F --> G[Student submits it to the secretary]
  D -- No --> H[Student attends]
  G --> H
  H --> I[Student writes name, number and signature on the paper list]
  I --> J[Student fills in the community points form]
  J --> K([University records the points])
```

| Step | Where it can go wrong | What the MVP changes |
|---|---|---|
| Google Form | No seat limit, no reminder, no link to attendance | Registration in the app |
| Finding the place | Only a room name in a message | Map pin, maps app, written steps |
| Paper list | Slow queue, unreadable names | QR check-in runs next to it; the list can be printed ready-filled |
| Points form | Student forgets the name, date or club | My Activities keeps every field, ready to copy |
| Absence form | Details collected at the last minute | Details saved early in the form's order |

The app does not replace the signature, the doctor's approval or the secretary's step.
