# Campus Events

An Android app for events at Applied Science Private University, Amman: discover, register, get there, check in, and keep the activity record. Student project, pilot version. Arabic first, with English.

**Start with [docs/PROGRESS.md](docs/PROGRESS.md)**: what works, what was tested, and what the founder still has to do.

## Run it

Needs Flutter 3.50, Docker and the Supabase CLI.

```
supabase start -x studio,imgproxy,logflare,vector,postgres-meta,supavisor,edge-runtime
supabase db reset                                             # tables and fake data
flutter run --dart-define-from-file=env/emulator.env          # Android emulator
```

Sign-in codes arrive at http://127.0.0.1:54324. Fake accounts:

| Who | Sign in with |
|---|---|
| Student | `900000001` |
| Club president | `900000021` |
| Faculty admin (staff sign-in) | `it.admin@staff.example` |
| Super admin (staff sign-in) | `super.admin@staff.example` |

## Test it

```
flutter analyze
flutter test test/unit test/widget     # no server needed
tool/test_db.sh                        # access rules and database functions
flutter test test/backend              # the API, as an attacker would use it
```

The on-device test is described at the top of `integration_test/core_loop_test.dart`.

## Layout

`lib/features/<feature>/{domain,data,presentation}`: rules, Supabase, screens. `lib/app/di.dart` joins them. The server decides everything that matters (seats, points, check-in, access); the app only shows it. Decisions are in [docs/ASSUMPTIONS.md](docs/ASSUMPTIONS.md).
