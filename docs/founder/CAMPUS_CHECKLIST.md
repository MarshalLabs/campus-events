# Campus location check

Take a phone with Google Maps. Allow about one hour. The positions in the app are building centres from OpenStreetMap, so all of them are marked "unverified".

For each building:

1. Stand at the main entrance. Hold your finger on your position in Google Maps and copy the two numbers.
2. In the app open the building and press "Get directions" from somewhere else on campus. Does it lead to the door?
3. Take a photo of the entrance with no people or car plates in it.
4. Check the building's name on its sign, in Arabic and English.

| Place | Entrance position | Name correct? | Directions reach the door? | Photo |
|---|---|---|---|---|
| | | | | |

For each hall that clubs use (start with 3 to 5):

| Hall | Building | Floor | Steps from the entrance, one per line (AR) | Steps (EN) |
|---|---|---|---|---|
| | | | | |

Write steps like this: "ادخل من الباب الرئيسي" / "اصعد إلى الطابق الثاني" / "القاعة الثالثة على اليسار".

To save places, run this in the Supabase SQL editor, once per place:

```sql
update locations set lat = 32.0, lng = 35.9, is_verified = true,
  directions_ar = E'الخطوة الأولى\nالخطوة الثانية', directions_en = E'Step one\nStep two'
where name_en = 'NAME';
```

The warning "not checked on campus yet" disappears when `is_verified` is true.

## The way, step by step

The app shows the way to a hall one step at a time, each with a picture. The steps in it now are **invented** for one sample hall (قاعة تجريبية أ), so the app says that nobody tried them. Walk each way once and fill in one row per step. Add rows if you need more.

For each step: write what to do in one short sentence, and what the student sees when they did it right. Take one photo, upright, standing where the student stands, with no faces or car plates.

### From the main gate

| Step | In the app now | True on campus? | Correct text (AR / EN) | What you see when it is right | Photo file |
|---|---|---|---|---|---|
| 1 | ابدأ من البوابة الرئيسية / Start at the main gate | | | | |
| 2 | امشِ في الممر المشجّر / Walk along the tree path | | | | |
| 3 | ادخل المكتبة / Enter the Library | | | | |
| 4 | اصعد إلى الطابق الأول / Go up to the first floor | | | | |
| 5 | وصلت إلى القاعة / You are at the hall | | | | |

### From the main gate, without stairs

| Step | In the app now | True on campus? | Correct text (AR / EN) | What you see when it is right | Photo file |
|---|---|---|---|---|---|
| 1 | ابدأ من البوابة الرئيسية / Start at the main gate | | | | |
| 2 | امشِ في الممر المشجّر / Walk along the tree path | | | | |
| 3 | ادخل المكتبة / Enter the Library | | | | |
| 4 | وصلت إلى القاعة / You are at the hall | | | | |

### From the car park

| Step | In the app now | True on campus? | Correct text (AR / EN) | What you see when it is right | Photo file |
|---|---|---|---|---|---|
| 1 | اخرج من موقف السيارات / Leave the car park | | | | |
| 2 | ادخل المكتبة / Enter the Library | | | | |
| 3 | وصلت إلى القاعة / You are at the hall | | | | |

To save one step, run this in the Supabase SQL editor. Put the photo in the `public-media` storage first and copy its link.

```sql
update route_steps set
  title_ar = '…', title_en = '…', text_ar = '…', text_en = '…',
  landmark_ar = '…', landmark_en = '…', photo_url = 'https://…', is_verified = true
where location_id = (select id from locations where name_en = 'NAME')
  and start_point = 'gate' and is_step_free = false and position = 1;
```

`start_point` is `gate`, `faculty` or `parking`. Use `insert into route_steps (location_id, start_point, is_step_free, position, title_ar, title_en)` for a new step. The warning disappears when every step of that way is verified.
