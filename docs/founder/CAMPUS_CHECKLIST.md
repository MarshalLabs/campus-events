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

To save them, run this in the Supabase SQL editor, once per place:

```sql
update locations set lat = 32.0, lng = 35.9, is_verified = true,
  directions_ar = E'الخطوة الأولى\nالخطوة الثانية', directions_en = E'Step one\nStep two'
where name_en = 'NAME';
```

The warning "not checked on campus yet" disappears when `is_verified` is true.
