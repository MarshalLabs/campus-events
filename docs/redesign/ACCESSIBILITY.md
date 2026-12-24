# Accessibility check, 24 December 2026

Target: WCAG 2.2 AA. This was checked by tests and by using TalkBack 15 on an Android 15 emulator, in Arabic. **Nobody who uses TalkBack every day has tried it yet, so do not call the app fully accessible.**

## What the tests check, on every screen

| Check | How |
|---|---|
| Text contrast 4.5:1, icons and borders 3:1 | Both themes |
| Touch targets 48 dp, and every one has a name | Both languages, normal and 200% text |
| Nothing overflows | Both languages, normal and 200% text |
| A title marked as a heading, with a level | Both languages. Sign-in and search are left out of this rule |
| Read in the order it is seen | Both languages |
| Holding a tab shows its name large | English, 200% text |
| A keyboard reaches the main button, and a 3 px ring shows where it is | Event details |
| "Remove animations" | Opening a page |
| After a decision the admin hears the next request | Review |

## What TalkBack said

Buttons, order and headings were right after the fixes below.

**Student, register for an event.** Home reads: greeting, search, the main card ("تحدث الآن، ورشة أساسيات Git، قاعة تجريبية أ…"), "سجّل حضورك، Button", "الطريق، Button", then the days ("الجمعة، 25 كانون الأول، فعالية واحدة"), then each event in one sentence. On the event: name, club, time, place, "كيف تصل؟", facts, points, seats left, "سجّل في الفعالية، Button". After pressing it: "تم تسجيلك".

**Student, walk to the hall.** "1 من 5، Heading", then what to do and what you will see, then "لم أجد المكان", "السابق، disabled", "التالي".

**Club, start check-in.** The account sheet reads "التبديل إلى، Heading", "طالب", "نادي هندسة البرمجيات". The club opens on its event: "ابدأ تسجيل الحضور، Button". The next page says "رمز تسجيل الحضور. يمسحه الطلبة من التطبيق" and "لا يوجد حضور بعد من 40 مقعداً". It stayed quiet for the next 33 seconds.

**Admin, decide on a request.** "الطلب 1 من 2", the event, its facts, the points buttons, "رفض", "موافقة ونشر". Approving without points says "حدّد النقاط قبل الموافقة. الصفر مقبول." With points: "نُشرت الفعالية".

## What it found, and what changed

| Problem | Fix |
|---|---|
| No heading was announced as a heading, on any screen | Android needs a heading level. Added everywhere, and to the test |
| The Arabic word for closing a sheet was "رفض", the same word as Reject. The background was called "تمويه" | Now "إغلاق" and "خلفية الصفحة" |
| "Next" on the walking screen said "2 of 5" but not the instruction | It says the whole step once |
| After registering, the first thing read was the close handle | The sheet starts with "تم تسجيلك" |
| Some subtitles were read before their titles, and Back came last on event pages | Order fixed on all screens |
| The chosen workspace was shown only with colour and a tick | It is also said to be selected |
| The page lost its place when loading ended | The loading shapes cannot be focused. "Loading" is said only if it takes more than 0.6 seconds |
| After an approval the next request came without a word | "الطلب التالي" and its name are said |
| At 200% text the bottom block covered half of the event, and a long faculty name was cut | Only the button stays at the bottom, and the name wraps |
| "Previous" on the first step looked like a button that works | It now looks disabled too |
| The keyboard covered the sign-in button | The picture makes room while typing |

Fixes for the selected workspace and the next request are covered by the tests or by the code, but were not listened to again. The step text and the sheet that starts with "تم تسجيلك" were also not listened to again after their fix. The changes made after the design and code reviews (large text, disabled look, new wording of the buttons) were checked by tests and screenshots only.

## Colour blindness

Home, event, Attended, club and review were looked at with simulated red and green blindness. Every status has words, so none depends on colour.

## Needs a real person

- Someone who uses TalkBack every day, in Arabic, on a real phone.
- TalkBack in English. Only the tests cover the English reading order.
- Scanning the code without seeing. The other way is "سجّل يدوياً", done by the club.
- Placing a booth on the map needs a tap on the right point. There is no way to do it by TalkBack. The booth is optional.
- Switch access and a real keyboard.
