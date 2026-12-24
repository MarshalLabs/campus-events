# Setup guide

Everything here needs an account in your name, so I did not do it. Prices and limits change: read them on each site before you choose. Do the steps in this order.

Keep passwords and secret keys in a password manager. Never put them in this project's files, in a chat, or in the app.

## 1. Supabase (database and sign-in)

1. Create an account at supabase.com and a new project. Choose the region nearest to Jordan and save the database password.
2. In a terminal, in this folder:
   ```
   supabase login
   supabase link --project-ref YOUR_PROJECT_REF
   supabase db push
   ```
   This creates the tables and rules. It does **not** load the fake students.
3. Load the faculties and buildings: open the SQL editor, paste `supabase/seed.sql`, run it. Do **not** run `seed_demo.sql` there.
4. Turn on the sign-up check: Authentication > Hooks > "Before user created" > Postgres function `public.before_user_created`. Without it a second check in the database still blocks other emails, but the message is less clear.
5. Authentication > Email: code length 6, expiry 600 seconds. Paste `supabase/templates/code.html` into **both** the "Magic link" and "Confirm signup" templates.
6. Make yourself super admin. Run this with your staff email, then sign in to the app with it once, then run the second part:
   ```sql
   insert into staff_allowlist (email) values ('YOUR_STAFF_EMAIL');
   -- after signing in once:
   insert into user_roles (user_id, role) select id, 'super_admin' from auth.users where email = 'YOUR_STAFF_EMAIL';
   ```

## 2. Email sending (SMTP)

Supabase's own email is only for trying things out and sends very few messages. Choose an email service, verify a domain you own, then enter its host, port, user and password in Authentication > SMTP. Raise the email limit in Authentication > Rate limits before the event.

Test it with your own university address. Universities often filter new senders, so also look in spam. If codes don't arrive, ask the IT department to allow your sending address.

## 3. Map tiles

The development map uses OpenStreetMap's own servers, which are not meant for published apps. Create a key at a tile provider (for example MapTiler or Stadia Maps), restrict it to the app if they allow it, and put the address in `env/production.env` as `MAP_TILE_URL`, with the credit text they ask for in `MAP_ATTRIBUTION`.

## 4. Firebase (push notifications)

Until this is done, notifications appear only while the app is open.

1. Create a project at console.firebase.google.com and add an Android app with the package name `dev.campusevents.campus_events`.
2. From Project settings > General, copy the API key, app ID, sender ID and project ID into `env/production.env`.
3. Project settings > Service accounts > Generate new private key. This file is **secret**.
4. Upload the sender:
   ```
   supabase functions deploy push-dispatch --no-verify-jwt
   supabase secrets set PUSH_SECRET=A_LONG_RANDOM_TEXT FCM_SERVICE_ACCOUNT="$(cat path/to/key.json)"
   ```
5. Tell the database where it is, in the SQL editor:
   ```sql
   insert into private.settings (key, value) values
     ('push_url', 'https://YOUR_PROJECT_REF.supabase.co/functions/v1/push-dispatch'),
     ('push_secret', 'THE_SAME_LONG_RANDOM_TEXT')
   on conflict (key) do update set value = excluded.value;
   ```

## 5. The app

1. Copy `.env.example` to `env/production.env` and fill it in. Git ignores this file.
2. Create a signing key and keep a backup. If you lose it you cannot update the app:
   ```
   keytool -genkey -v -keystore ~/campus-events.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
3. Create `android/key.properties` (also ignored by git):
   ```
   storeFile=/home/YOU/campus-events.jks
   storePassword=…
   keyAlias=upload
   keyPassword=…
   ```
4. Build:
   ```
   flutter build apk --release --split-per-abi --dart-define-from-file=env/production.env
   ```

## 6. The official logo

When the university sends the file, put it in `assets/brand/` as a PNG, add `- assets/brand/` under `assets:` in `pubspec.yaml`, and set `logoAsset` in `lib/core/config/brand.dart`. After written approval, set `approvedByUniversity = true`. Only then the app shows the logo, and this also removes "Student project, pilot version". Do not redraw or recolour the logo.
