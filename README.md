<p align="center"><img src="docs/readme/icon.svg" alt="" width="96" height="96"></p>
<h1 align="center">Campus Events</h1>
<p align="center">An Android app for events at Applied Science Private University, Amman:<br>
find an event, register, walk to it, check in, and keep a record of what you attended.<br>
Arabic and English.</p>
<p align="center"><a href="https://github.com/MarshalLabs/campus-events/actions/workflows/ci.yml"><img src="https://github.com/MarshalLabs/campus-events/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI status"></a></p>
<p align="center"><a href="#العربية">العربية</a></p>

![Four screens: a student's home page, one step of the walk to a hall, a club on the day of its event, and an admin reviewing a request](docs/readme/cover.png)

**A student project, in its pilot version.** It is not an official app of the university, and the university has not
approved it yet. It has not been used at a real event.

> [!NOTE]
> The pictures show the new design, which is on the [`redesign`](https://github.com/MarshalLabs/campus-events/tree/redesign)
> branch and not merged yet. `main` still has the first design, without the step by step walk.

## Why

Students miss workshops and competitions because they don't know when or where they are, or which club to ask. Some can't find
the hall. Others attend, and then their community points are never recorded. These are our own
observations. Interviews with students and clubs come next.

Campus Events puts the whole way in one place: **discover, register, get there, check in, activity saved.**

## What it does

**For students**

- **Home shows what is on now**, then today and the days after. Search by name, type, club, faculty, or date.
- **Register in two taps.** The app shows the seats left. When an event is full you join a waitlist, and the first in
  line gets a seat when someone cancels.
- **Find the hall.** A campus map, a choice of where you start, and one instruction at a time with a picture. You can ask for a route
  without stairs. Google Maps is the second option.
- **Check in with a QR code** on the organizer's screen. It changes every 30 seconds, so an old photo of it doesn't work.
- **Keep the record.** Every activity you attended, with its points, ready to copy to the paper form.
- **Absence details.** When an event excuses you from a lecture, the app prepares what the paper form asks for.
- **A channel for each event**, where only the organizers write, with reminders one day and one hour before.
- **Outside ASU.** Competitions and events outside the university, on their own list, with their registration deadline.

**For clubs**

- **Today** shows the event that is on, how many came, and one button that starts check-in.
- **Create an event in steps** and send it for approval. A club can't set its own points.
- **Attendance** as a CSV file, or as a PDF to print with a column for signatures.

**For faculty admins**

- **One request at a time.** Approve with points, or reject with a reason that goes to the club.
- **Only their own faculty.** A super admin manages faculties, clubs, and staff.

**For everyone**

- **Arabic first, and English**, in light and dark mode.
- **Built for accessibility.** Text up to 200%, large touch targets, labels for screen readers, and no status shown by colour alone.
  Nobody who uses a screen reader every day has tried it yet.
- **Works without internet for reading.** It shows the last saved data and says so.

| Event details | Directions, in English and dark mode | Checked in |
| :---: | :---: | :---: |
| <img src="docs/readme/event.png" alt="An event with its time, place, points and seats left" width="250"> | <img src="docs/readme/directions.png" alt="The way to a hall in three steps, with a step-free choice" width="250"> | <img src="docs/readme/checked-in.png" alt="Attendance recorded, five points added" width="250"> |
| **My Events, Attended** | **The club's check-in code** | **Outside ASU** |
| <img src="docs/readme/my-events.png" alt="Points recorded in the app, and the activities attended" width="250"> | <img src="docs/readme/check-in-code.png" alt="The QR code that students scan, with a live count" width="250"> | <img src="docs/readme/outside.png" alt="Competitions outside the university with their deadlines" width="250"> |

The app drew these screens itself. The people, events, and numbers in them are invented.

**About points:** the app only records them. They count at the university after the student hands in the paper form and it is
accepted.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50, Docker, the
[Supabase CLI](https://supabase.com/docs/guides/local-development), and an Android emulator. Everything runs on your computer, with invented data.

```sh
git clone https://github.com/MarshalLabs/campus-events.git
cd campus-events
git switch redesign        # the new design; skip this line for the first one

supabase start -x studio,imgproxy,logflare,vector,postgres-meta,supavisor,edge-runtime
supabase db reset          # creates the tables and the sample data
flutter run --dart-define-from-file=env/emulator.env
```

Sign in with one of these accounts. The code arrives at http://127.0.0.1:54324, not in a real inbox.

| Who | Sign in with |
| --- | --- |
| Student | `900000001` |
| Club president | `900000021` |
| Faculty admin (staff sign-in) | `it.admin@staff.example` |
| Super admin (staff sign-in) | `super.admin@staff.example` |

To put it online for real, follow [the setup guide](docs/founder/SETUP.md).

## How it is built

**Flutter** for the app, **Supabase** (PostgreSQL) for data, sign-in, and files. State is in Riverpod, pages in
go_router, the map in flutter_map with OpenStreetMap.

- **The server decides everything that matters**: seats, points, check-in, and who may see what. The app only shows it.
- **Sign-in is a code by email**, with no password. Only student addresses, and staff that the super admin added, can get in.
- **Each feature is one folder** with three parts: `domain` for the rules, `data` for Supabase, `presentation` for the screens.

```
lib/features/     events, registration, check_in, campus_map, points, absence, channels, admin …
lib/app/di.dart   joins the parts
supabase/         tables, access rules, scheduled jobs, sample data, and SQL tests
test/             rules, screens, full journeys, and attacks on the API
```

## Tests

```sh
flutter analyze
flutter test test/unit test/widget     # no server needed
tool/test_db.sh                        # access rules and database functions; needs psql
flutter test test/backend              # the API, used as an attacker would
```

The last two need the local server. All of this runs on GitHub after each push to `main`, and for each pull request.

| What | `main` | `redesign` |
| --- | ---: | ---: |
| Database rules and functions | 181 | 193 |
| The API used directly, with 8 students racing for the last seat | 12 | 14 |
| App rules, journeys, and every screen in both languages | 386 | 598 |

All of them passed on 24 December 2026: `main` on GitHub, `redesign` on the developer's computer. The core loop, from
sign-in to a saved activity, also passed on an Android 15 emulator.

## Not finished, not tested

- **A real phone.** The camera reading a code, the location on campus, and the check-in distance.
- **Real places.** Building positions come from OpenStreetMap. The hall and the walking steps are samples. The app marks a route that nobody
  has walked.
- **Real email, and push notifications** while the app is closed. They need accounts that don't exist yet.
- **Real people.** No interviews and no usability test yet.
- **The university's written permission**, its logo, and a pilot with one club.
- **iPhone.** This version is for Android only.

## Documents

| | |
| --- | --- |
| [Progress](docs/PROGRESS.md) | What works, what was tested, and what is left |
| [Requirements](docs/REQUIREMENTS.md) | Every feature, when it is accepted, and where it is tested |
| [Flows](docs/flows/FLOWS.md) | How each role moves through the app |
| [Assumptions and decisions](docs/ASSUMPTIONS.md) | What still needs checking, and why things are the way they are |
| [University facts](docs/UNIVERSITY.md) | Where each fact about the university comes from |
| [Pilot checklist](docs/founder/PILOT_CHECKLIST.md) | What to do before and during the first real event |

## Credit and license

Made by [Mohammad Abu-aisheh](https://mohammadabuaisheh.me) ([MarshalLabs](https://github.com/MarshalLabs)) as a student project at Applied Science Private University.

The code has no license yet, so all rights are reserved for now. The fonts are Zain and IBM Plex Sans Arabic, both under the SIL Open Font
License ([Zain](assets/fonts/OFL-Zain.txt), [IBM Plex Sans Arabic](assets/fonts/OFL-IBMPlexSansArabic.txt)). Map data is © OpenStreetMap contributors.

**The university's name belongs to the university.** Its logo is not in this project, and the icon above is not its logo.

---

<div dir="rtl">

## العربية

تطبيق **Campus Events** للأندرويد مخصّص لفعاليات جامعة العلوم التطبيقية الخاصة في عمّان: تجد الفعالية، وتسجّل فيها، وتصل إليها، وتسجّل حضورك، ويبقى عندك سجل بما حضرته. يعمل بالعربية والإنجليزية.

![أربع شاشات: الصفحة الرئيسية للطالب، وخطوة من الطريق إلى القاعة، وصفحة النادي يوم الفعالية، ومراجعة الإدارة لطلب](docs/readme/cover-ar.png)

**مشروع طلابي في نسخته التجريبية.** ليس تطبيقًا رسميًا للجامعة، ولم توافق عليه الجامعة بعد، ولم يُستخدم في فعالية حقيقية حتى الآن.

الصور من التصميم الجديد الموجود على فرع `redesign`، ولم يُدمج بعد. الأسماء والفعاليات والأرقام فيها غير حقيقية.

### لماذا

تفوت الطلبة ورشٌ ومسابقات لأنهم لا يعرفون موعدها أو مكانها أو النادي المسؤول عنها. وبعضهم لا يجد القاعة، وبعضهم يحضر ثم لا تُسجَّل نقاطه. هذه ملاحظاتنا نحن، والخطوة التالية مقابلة الطلبة والأندية.

### ماذا يقدّم للطالب

- **ما يحدث الآن أولًا**، ثم فعاليات اليوم والأيام التالية، مع بحث حسب الاسم والنوع والنادي والكلية والتاريخ.
- **تسجيل بضغطتين.** ترى المقاعد الباقية، وإذا امتلأت الفعالية تدخل قائمة الانتظار.
- **الطريق إلى القاعة** خطوة بخطوة مع صورة لكل خطوة، ويمكنك طلب طريق بلا درج.
- **تسجيل الحضور برمز QR** يتغيّر كل 30 ثانية، فلا تنفع صورة قديمة له.
- **سجل فعالياتك ونقاطك**، جاهز للنسخ إلى النموذج الورقي.
- **بيانات نموذج الغياب** للفعاليات التي تشمل عذرًا عن المحاضرة.
- **قناة لكل فعالية** يكتب فيها المنظّمون فقط، وتذكير قبل يوم وقبل ساعة.
- **فعاليات خارج الجامعة** في قائمة منفصلة، مع آخر موعد للتسجيل.

### للأندية والإدارة

- **النادي** ينشئ الفعالية ويرسلها للموافقة، ويبدأ تسجيل الحضور بزر واحد، ويصدّر كشف الحضور CSV أو PDF. لا يستطيع النادي تحديد نقاط فعالياته.
- **إدارة الكلية** تراجع الطلبات واحدًا واحدًا، فتوافق وتحدّد النقاط، أو ترفض مع ذكر السبب، ولكليتها فقط.

**عن النقاط:** التطبيق يسجّلها فقط. تُحتسب في الجامعة بعد تسليم النموذج الورقي وقبوله.

### ما لم يكتمل أو يُجرَّب بعد

- التجربة على هاتف حقيقي: الكاميرا، والموقع داخل الجامعة.
- مواقع المباني من OpenStreetMap، أما القاعة وخطوات الطريق فتجريبية.
- البريد الحقيقي، والإشعارات والتطبيق مغلق.
- المقابلات وتجربة الاستخدام مع طلبة حقيقيين.
- موافقة الجامعة الخطية وشعارها، وتجربة أولى مع نادٍ واحد.
- نسخة آيفون. هذه النسخة لأندرويد فقط.

### التشغيل

الأوامر والحسابات التجريبية في قسم [Run it](#run-it) أعلاه.

### الحقوق

أعدّه [محمد أبوعيشه](https://mohammadabuaisheh.me/ar/) ([MarshalLabs](https://github.com/MarshalLabs)) كمشروع طلابي في جامعة العلوم التطبيقية الخاصة. لم تُحدَّد رخصة للكود بعد، فجميع الحقوق محفوظة حاليًا. اسم الجامعة ملك لها، وشعارها غير موجود في هذا المشروع، والأيقونة أعلاه ليست شعارها.

</div>
