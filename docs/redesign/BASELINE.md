# Baseline, 24 December 2026

Commit `9de23d7`, before any redesign work. Screenshots: [before/](before/).

| Check | Result |
|---|---|
| `flutter analyze` | No problems |
| Rules, journeys and screens (`test/unit test/widget`) | All pass |
| API tests (`test/backend`) | 12 pass |
| Database tests | 181 pass on clean data, in the GitHub run of this commit. On this computer some fail, because the founder changed the sample events while testing on a phone. They need `supabase db reset` first |
