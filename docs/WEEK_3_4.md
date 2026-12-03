# GreenLand Week 3–4 demo

## Set up Supabase

- For a new Supabase project, run [the schema](../supabase/schema.sql) in the SQL Editor.
- For a project that already has GreenLand tables, run [the Week 3–4 migration](../supabase/migrations/202612030001_week_3_4.sql). It preserves the existing records and removes the former public access policies.
- Configure the app with the project URL and its **publishable** key. Copy [the config example](../assets/config/supabase.env.example) to the ignored `assets/config/supabase.env`, or pass `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` with `--dart-define`. Keep database credentials and service-role keys on the server.

Create two test users in Supabase Auth, or register and confirm two email addresses. Sign in as each user once. The app opens an existing greenhouse owned by that user or creates one with its own settings and equipment records.

From a machine with database-owner access, seed one **test** greenhouse with seven days of hourly history. Copy its ID from `public.greenhouses`.

```bash
psql "$DATABASE_URL" -v greenhouse_id='TEST_GREENHOUSE_ID' -f supabase/seed_week3.sql
```

The seed includes a 45 °C temperature and 22% soil-moisture sample. It does not operate equipment while inserting historical readings.

Run the simulator for the same greenhouse. Set `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, and `GREENHOUSE_ID` in the simulator's environment, then run:

```bash
python3 -m simulator.main --mode live
```

## Build and demonstrate

```bash
flutter build apk --debug
```

The APK is at `build/app/outputs/flutter-apk/app-debug.apk`.

1. Open Sign in, try a wrong password, then sign in and open all four tabs.
2. Show the greenhouse, telemetry, actuators, and settings tables in Supabase. Use Analytics to show the seeded history.
3. With Dashboard visible, change the current test reading in Supabase or insert a new row for the same greenhouse. Watch the four readings and the last update time change without a restart.
4. In Controls, turn irrigation, ventilation, heating, and lighting on and off. The app shows the time to the confirmed database response. Check the matching row in Supabase.
5. Sign out and sign in with the second account. Check that it only shows its own greenhouse and settings.

The Flutter data layer is in [lib/services](../lib/services). Supabase RLS enforces greenhouse ownership for reads and writes, and Realtime sends changes for the signed-in user's greenhouse.
