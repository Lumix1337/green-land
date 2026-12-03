BEGIN;

-- A policy's name does not restrict its role. Remove the former public policies.
DROP POLICY IF EXISTS "Anon can insert telemetry" ON public.telemetry;
DROP POLICY IF EXISTS "Anon can select telemetry" ON public.telemetry;
DROP POLICY IF EXISTS "Anon can select actuators" ON public.actuators;
DROP POLICY IF EXISTS "Anon can update actuators" ON public.actuators;
DROP POLICY IF EXISTS "Anon can insert actuators" ON public.actuators;
DROP POLICY IF EXISTS "Anon can insert alerts" ON public.alerts;

ALTER TABLE public.settings ALTER COLUMN language SET DEFAULT 'en';
ALTER TABLE public.greenhouses ALTER COLUMN name SET DEFAULT 'Greenhouse #1';

-- Create one equipment row and one settings row for every new greenhouse.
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

INSERT INTO public.actuators (greenhouse_id) SELECT id FROM public.greenhouses
  ON CONFLICT (greenhouse_id) DO NOTHING;
INSERT INTO public.settings (greenhouse_id) SELECT id FROM public.greenhouses
  ON CONFLICT (greenhouse_id) DO NOTHING;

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

-- Preserve user-defined rules and apply the editable thresholds only in automatic mode.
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
BEGIN
  SELECT * INTO configuration FROM public.settings WHERE greenhouse_id = NEW.greenhouse_id;
  IF NOT FOUND OR NOT configuration.auto_mode THEN RETURN NEW; END IF;

  IF NEW.soil_moisture < configuration.min_soil_moisture THEN
    UPDATE public.actuators SET irrigation = true
    WHERE greenhouse_id = NEW.greenhouse_id AND NOT irrigation;
  END IF;

  IF NEW.air_temp > configuration.max_air_temp THEN
    UPDATE public.actuators SET ventilation = true
    WHERE greenhouse_id = NEW.greenhouse_id AND NOT ventilation;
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
  RETURN NEW;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.check_automation_rules() FROM PUBLIC;

COMMIT;
