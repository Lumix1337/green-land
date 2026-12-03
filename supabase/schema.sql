-- ========================================================
-- 🌱 GREENLAND: MASTER PRODUCTION DATABASE SCHEMA (v2.0)
-- Role: Backend & Cloud Lead (Void)
-- Modules: M1 (Auth/RLS), M2 (Telemetry), M3 (Actuators/Emergency),
--          M4 (Automation Engine), M5 (Alerts), M6 (Analytics View),
--          M7 (Settings/Tariffs), M8 (Offline/Resilience)
-- Run on a fresh database only. Use supabase/migrations for existing databases.
-- ========================================================

-- ========================================================
-- 1. ТАБЛИЦА ТЕПЛИЦ (GREENHOUSES — M1 ISOLATION)
-- ========================================================
CREATE TABLE greenhouses (
  id TEXT PRIMARY KEY,
  owner_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL DEFAULT 'Greenhouse #1',
  area_sqm NUMERIC NOT NULL DEFAULT 800,
  location TEXT NOT NULL DEFAULT 'Almaty suburbs',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE greenhouses ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own greenhouses"
  ON greenhouses FOR SELECT USING (owner_id = auth.uid());
CREATE POLICY "Users can insert own greenhouses"
  ON greenhouses FOR INSERT WITH CHECK (owner_id = auth.uid());
CREATE POLICY "Users can update own greenhouses"
  ON greenhouses FOR UPDATE USING (owner_id = auth.uid());

-- ========================================================
-- 2. ТАБЛИЦА ТЕЛЕМЕТРИИ (M2 — REALTIME ПОКАЗАНИЯ)
-- ========================================================
CREATE TABLE telemetry (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  greenhouse_id TEXT NOT NULL REFERENCES greenhouses(id) ON DELETE CASCADE,
  air_temp NUMERIC NOT NULL DEFAULT 24.2,        -- °C
  air_humidity NUMERIC NOT NULL DEFAULT 62.0,    -- %
  soil_moisture NUMERIC NOT NULL DEFAULT 45.5,   -- %
  light_level NUMERIC NOT NULL DEFAULT 12400.0,  -- Lux
  timestamp TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_telemetry_timestamp ON telemetry(greenhouse_id, timestamp DESC);
ALTER TABLE telemetry ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own telemetry"
  ON telemetry FOR SELECT
  USING (greenhouse_id IN (SELECT id FROM greenhouses WHERE owner_id = auth.uid()));
CREATE POLICY "Users can insert own telemetry"
  ON telemetry FOR INSERT
  WITH CHECK (greenhouse_id IN (SELECT id FROM greenhouses WHERE owner_id = auth.uid()));

-- ========================================================
-- 3. ТАБЛИЦА ПРИВОДОВ (M3 — ДИСТАНЦИОННОЕ УПРАВЛЕНИЕ)
-- ========================================================
CREATE TABLE actuators (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  greenhouse_id TEXT NOT NULL REFERENCES greenhouses(id) ON DELETE CASCADE,
  irrigation BOOLEAN NOT NULL DEFAULT false,     -- Капельный полив
  ventilation BOOLEAN NOT NULL DEFAULT false,    -- Сервопривод фрамуг/окон
  heater BOOLEAN NOT NULL DEFAULT false,         -- Отопление / тепловентилятор
  lighting BOOLEAN NOT NULL DEFAULT false,       -- Фитоосвещение
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_latency_ms INTEGER NOT NULL DEFAULT 800  -- Задержка отклика (ТЗ <5с)
);

CREATE UNIQUE INDEX idx_actuators_greenhouse ON actuators(greenhouse_id);
ALTER TABLE actuators ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own actuators"
  ON actuators FOR SELECT
  USING (greenhouse_id IN (SELECT id FROM greenhouses WHERE owner_id = auth.uid()));
CREATE POLICY "Users can update own actuators"
  ON actuators FOR UPDATE
  USING (greenhouse_id IN (SELECT id FROM greenhouses WHERE owner_id = auth.uid()));

-- ========================================================
-- 4. ТАБЛИЦА НАСТРОЕК И ТАРИФОВ (M7 + SIGNATURE FEATURE)
-- ========================================================
CREATE TABLE settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  greenhouse_id TEXT NOT NULL REFERENCES greenhouses(id) ON DELETE CASCADE,
  auto_mode BOOLEAN NOT NULL DEFAULT true,
  min_soil_moisture NUMERIC NOT NULL DEFAULT 30.0,
  max_air_temp NUMERIC NOT NULL DEFAULT 28.0,
  min_air_temp NUMERIC NOT NULL DEFAULT 18.0,
  day_tariff_kzt NUMERIC NOT NULL DEFAULT 28.50,     -- Алматы день ₸/кВт·ч
  night_tariff_kzt NUMERIC NOT NULL DEFAULT 11.20,   -- Алматы ночь ₸/кВт·ч
  monthly_saved_tenge NUMERIC NOT NULL DEFAULT 48200.0, -- Экономия в тенге
  language TEXT NOT NULL DEFAULT 'en',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX idx_settings_greenhouse ON settings(greenhouse_id);
ALTER TABLE settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own settings"
  ON settings FOR SELECT
  USING (greenhouse_id IN (SELECT id FROM greenhouses WHERE owner_id = auth.uid()));
CREATE POLICY "Users can update own settings"
  ON settings FOR UPDATE
  USING (greenhouse_id IN (SELECT id FROM greenhouses WHERE owner_id = auth.uid()));

-- ========================================================
-- 5. ТАБЛИЦА АЛЕРТОВ (M5 — ЖУРНАЛ АВАРИЙНЫХ СОБЫТИЙ)
-- ========================================================
CREATE TABLE alerts (
  id TEXT PRIMARY KEY,
  greenhouse_id TEXT NOT NULL REFERENCES greenhouses(id) ON DELETE CASCADE,
  type TEXT NOT NULL,                            -- overheat, freeze, drought, offline, custom
  severity TEXT NOT NULL DEFAULT 'warning',      -- info, warning, danger
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  timestamp TIMESTAMPTZ NOT NULL DEFAULT now(),
  is_dismissed BOOLEAN NOT NULL DEFAULT false,
  action_label TEXT,
  action_key TEXT
);

CREATE INDEX idx_alerts_greenhouse ON alerts(greenhouse_id, timestamp DESC);
ALTER TABLE alerts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own alerts"
  ON alerts FOR SELECT
  USING (greenhouse_id IN (SELECT id FROM greenhouses WHERE owner_id = auth.uid()));
CREATE POLICY "Users can update own alerts"
  ON alerts FOR UPDATE
  USING (greenhouse_id IN (SELECT id FROM greenhouses WHERE owner_id = auth.uid()));

-- ========================================================
-- 6. ТАБЛИЦА ПРАВИЛ АВТОМАТИКИ (M4 — RULE ENGINE)
-- ========================================================
CREATE TABLE automation_rules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  greenhouse_id TEXT NOT NULL REFERENCES greenhouses(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  condition_field TEXT NOT NULL,                 -- soil_moisture, air_temp, light_level
  condition_operator TEXT NOT NULL,              -- < или >
  condition_value NUMERIC NOT NULL,
  action_actuator TEXT NOT NULL,                 -- irrigation, ventilation, heater, lighting
  action_state BOOLEAN NOT NULL,                 -- true / false
  is_enabled BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE automation_rules ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own rules"
  ON automation_rules FOR ALL
  USING (greenhouse_id IN (SELECT id FROM greenhouses WHERE owner_id = auth.uid()));

-- ========================================================
-- 7. АКТИВАЦИЯ REALTIME ДЛЯ ВСЕХ КЛЮЧЕВЫХ ТАБЛИЦ
-- ========================================================
ALTER PUBLICATION supabase_realtime ADD TABLE telemetry;
ALTER PUBLICATION supabase_realtime ADD TABLE actuators;
ALTER PUBLICATION supabase_realtime ADD TABLE alerts;

-- ========================================================
-- 8. АВТОИНИЦИАЛИЗАЦИЯ ПРИ СОЗДАНИИ ТЕПЛИЦЫ
-- ========================================================
CREATE OR REPLACE FUNCTION public.initialize_greenhouse()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.actuators (greenhouse_id) VALUES (NEW.id)
    ON CONFLICT (greenhouse_id) DO NOTHING;
  INSERT INTO public.settings (greenhouse_id) VALUES (NEW.id)
    ON CONFLICT (greenhouse_id) DO NOTHING;
  RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.initialize_greenhouse() FROM PUBLIC;
DROP TRIGGER IF EXISTS initialize_greenhouse ON public.greenhouses;
CREATE TRIGGER initialize_greenhouse AFTER INSERT ON public.greenhouses
FOR EACH ROW EXECUTE FUNCTION public.initialize_greenhouse();

-- Generate the confirmation timestamp in the database, independent of device clocks.
CREATE OR REPLACE FUNCTION public.stamp_actuator_update()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at := clock_timestamp();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS stamp_actuator_update ON public.actuators;
CREATE TRIGGER stamp_actuator_update BEFORE UPDATE ON public.actuators
FOR EACH ROW EXECUTE FUNCTION public.stamp_actuator_update();

-- ========================================================
-- 9. ХРАНИМАЯ ПРОЦЕДУРА: АВАРИЙНЫЙ ОСТАНОВ (EMERGENCY STOP)
-- ========================================================
CREATE OR REPLACE FUNCTION public.emergency_stop(p_greenhouse_id TEXT)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.greenhouses
    WHERE id = p_greenhouse_id AND owner_id = auth.uid()
  ) THEN
    RAISE EXCEPTION 'Forbidden';
  END IF;

  UPDATE public.actuators
  SET irrigation = false,
      ventilation = false,
      heater = false,
      lighting = false,
      last_latency_ms = 450,
      updated_at = now()
  WHERE greenhouse_id = p_greenhouse_id;

  INSERT INTO public.alerts (id, greenhouse_id, type, severity, title, message, timestamp, action_label, action_key)
  VALUES (
    'alert_emergency_' || floor(extract(epoch from now())),
    p_greenhouse_id,
    'custom',
    'warning',
    'Emergency stop',
    'All greenhouse actuators were turned off by the operator.',
    now(),
    'Open controls',
    'controls'
  );

  RETURN jsonb_build_object(
    'success', true,
    'timestamp', now()
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.emergency_stop(TEXT) TO authenticated;

-- ========================================================
-- 10. ХРАНИМАЯ ПРОЦЕДУРА: ВОССТАНОВЛЕНИЕ СВЯЗИ (M8 RESILIENCE)
-- ========================================================
CREATE OR REPLACE FUNCTION public.restore_greenhouse_connection(p_greenhouse_id TEXT)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.greenhouses
    WHERE id = p_greenhouse_id AND owner_id = auth.uid()
  ) THEN
    RAISE EXCEPTION 'Forbidden';
  END IF;

  DELETE FROM public.alerts
  WHERE greenhouse_id = p_greenhouse_id AND type = 'offline';

  UPDATE public.actuators
  SET updated_at = now()
  WHERE greenhouse_id = p_greenhouse_id;

  RETURN jsonb_build_object(
    'online', true,
    'synced_at', now()
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.restore_greenhouse_connection(TEXT) TO authenticated;

-- ========================================================
-- 11. SQL VIEW: ПОЧАСОВАЯ АГРЕГАЦИЯ ДЛЯ ГРАФИКОВ M6
-- ========================================================
CREATE OR REPLACE VIEW public.hourly_telemetry_stats
WITH (security_invoker = true) AS
SELECT
  greenhouse_id,
  date_trunc('hour', timestamp) AS hour_bucket,
  round(avg(air_temp), 1) AS avg_temp,
  round(min(air_temp), 1) AS min_temp,
  round(max(air_temp), 1) AS max_temp,
  round(avg(soil_moisture), 1) AS avg_soil_moisture,
  round(avg(air_humidity), 1) AS avg_humidity,
  round(avg(light_level), 0) AS avg_light,
  count(*) AS total_samples
FROM public.telemetry
GROUP BY greenhouse_id, date_trunc('hour', timestamp)
ORDER BY hour_bucket DESC;

GRANT SELECT ON public.hourly_telemetry_stats TO authenticated;

-- ========================================================
-- 12. СЕРВЕРНЫЙ ТРИГГЕР: АВТОМАТИКА M4 + АВТО-АЛЕРТЫ M5
-- ========================================================
CREATE OR REPLACE FUNCTION public.check_automation_rules()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  configuration public.settings%ROWTYPE;
  rule public.automation_rules%ROWTYPE;
  sensor_value numeric;
  recent_alert_count integer;
BEGIN
  SELECT * INTO configuration FROM public.settings WHERE greenhouse_id = NEW.greenhouse_id;

  -- M4: Apply editable thresholds and user rules only when automatic mode is enabled
  IF FOUND AND configuration.auto_mode THEN
    IF NEW.soil_moisture < configuration.min_soil_moisture THEN
      UPDATE public.actuators SET irrigation = true
      WHERE greenhouse_id = NEW.greenhouse_id AND NOT irrigation;
    ELSIF NEW.soil_moisture >= configuration.min_soil_moisture + 5.0 THEN
      UPDATE public.actuators SET irrigation = false
      WHERE greenhouse_id = NEW.greenhouse_id AND irrigation;
    END IF;

    IF NEW.air_temp > configuration.max_air_temp THEN
      UPDATE public.actuators SET ventilation = true
      WHERE greenhouse_id = NEW.greenhouse_id AND NOT ventilation;
    ELSIF NEW.air_temp <= configuration.max_air_temp - 2.0 THEN
      UPDATE public.actuators SET ventilation = false
      WHERE greenhouse_id = NEW.greenhouse_id AND ventilation;
    END IF;

    IF NEW.air_temp < configuration.min_air_temp THEN
      UPDATE public.actuators SET heater = true
      WHERE greenhouse_id = NEW.greenhouse_id AND NOT heater;
    ELSIF NEW.air_temp >= configuration.min_air_temp + 2.0 THEN
      UPDATE public.actuators SET heater = false
      WHERE greenhouse_id = NEW.greenhouse_id AND heater;
    END IF;

    FOR rule IN SELECT * FROM public.automation_rules
        WHERE greenhouse_id = NEW.greenhouse_id AND is_enabled
        ORDER BY created_at, id LOOP
      sensor_value := CASE rule.condition_field
        WHEN 'air_temp' THEN NEW.air_temp
        WHEN 'air_humidity' THEN NEW.air_humidity
        WHEN 'soil_moisture' THEN NEW.soil_moisture
        WHEN 'light_level' THEN NEW.light_level
      END;
      IF rule.action_actuator IN ('irrigation', 'ventilation', 'heater', 'lighting') AND
         ((rule.condition_operator = '<' AND sensor_value < rule.condition_value) OR
          (rule.condition_operator = '>' AND sensor_value > rule.condition_value)) THEN
        EXECUTE format(
          'UPDATE public.actuators SET %1$I = $1 WHERE greenhouse_id = $2 AND %1$I IS DISTINCT FROM $1',
          rule.action_actuator
        ) USING rule.action_state, NEW.greenhouse_id;
      END IF;
    END LOOP;
  END IF;

  -- M5: Automatic overheat alert
  IF NEW.air_temp > COALESCE(configuration.max_air_temp, 28.0) THEN
    SELECT count(*) INTO recent_alert_count
    FROM public.alerts
    WHERE greenhouse_id = NEW.greenhouse_id
      AND type = 'overheat'
      AND timestamp > (now() - interval '10 minutes');

    IF recent_alert_count = 0 THEN
      INSERT INTO public.alerts (id, greenhouse_id, type, severity, title, message, timestamp, action_label, action_key)
      VALUES (
        'alert_overheat_' || floor(extract(epoch from now())),
        NEW.greenhouse_id,
        'overheat',
        'danger',
        'Warning: Overheating!',
        'Temperature reached ' || NEW.air_temp || '°C.',
        now(),
        'Open ventilation controls',
        'ventilation'
      );
    END IF;
  END IF;

  -- M5: Automatic drought alert
  IF NEW.soil_moisture < COALESCE(configuration.min_soil_moisture, 30.0) THEN
    SELECT count(*) INTO recent_alert_count
    FROM public.alerts
    WHERE greenhouse_id = NEW.greenhouse_id
      AND type = 'criticalDrought'
      AND timestamp > (now() - interval '10 minutes');

    IF recent_alert_count = 0 THEN
      INSERT INTO public.alerts (id, greenhouse_id, type, severity, title, message, timestamp, action_label, action_key)
      VALUES (
        'alert_drought_' || floor(extract(epoch from now())),
        NEW.greenhouse_id,
        'criticalDrought',
        'danger',
        'Low soil moisture',
        'Soil moisture dropped to ' || NEW.soil_moisture || '%.',
        now(),
        'Controls',
        'irrigation'
      );
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.check_automation_rules() FROM PUBLIC;

DROP TRIGGER IF EXISTS trg_automation_on_telemetry ON public.telemetry;
CREATE TRIGGER trg_automation_on_telemetry
  AFTER INSERT OR UPDATE ON public.telemetry
  FOR EACH ROW
  EXECUTE FUNCTION public.check_automation_rules();
