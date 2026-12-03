-- Set greenhouse_id to a test greenhouse. Run as the project database owner.
-- psql "$DATABASE_URL" -v greenhouse_id='test_greenhouse_id' -f supabase/seed_week3.sql
BEGIN;

SELECT set_config('greenland.seed_greenhouse', :'greenhouse_id', true);

DO $$
DECLARE
  target text := current_setting('greenland.seed_greenhouse');
  sample_hour timestamptz := date_trunc('hour', now());
  automation_enabled boolean;
BEGIN
  IF NOT EXISTS (SELECT FROM public.greenhouses WHERE id = target) THEN
    RAISE EXCEPTION 'Unknown test greenhouse: %', target;
  END IF;

  SELECT auto_mode INTO STRICT automation_enabled
  FROM public.settings WHERE greenhouse_id = target FOR UPDATE;

  -- Historical stress examples must not operate the equipment.
  UPDATE public.settings SET auto_mode = false WHERE greenhouse_id = target;
  INSERT INTO public.telemetry
    (id, greenhouse_id, air_temp, air_humidity, soil_moisture, light_level, timestamp)
  SELECT
    md5('week3:' || target || ':' || extract(epoch FROM reading_at)::bigint)::uuid,
    target,
    CASE WHEN hour_offset = 46 THEN 45 ELSE round((23 + 4 * sin(hour_offset * pi() / 12))::numeric, 1) END,
    round((63 - 8 * sin(hour_offset * pi() / 12))::numeric, 1),
    CASE WHEN hour_offset = 71 THEN 22 ELSE round((49 + 6 * cos(hour_offset * pi() / 72))::numeric, 1) END,
    round(greatest(250, 14500 * sin((extract(hour FROM reading_at AT TIME ZONE 'Asia/Almaty') - 6) * pi() / 14))),
    reading_at
  FROM generate_series(0, 168) AS series(hour_offset)
  CROSS JOIN LATERAL (SELECT sample_hour - hour_offset * interval '1 hour' AS reading_at) AS sample
  ON CONFLICT (id) DO NOTHING;
  UPDATE public.settings SET auto_mode = automation_enabled WHERE greenhouse_id = target;
END;
$$;

COMMIT;
