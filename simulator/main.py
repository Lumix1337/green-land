"""
CLI Entrypoint for GreenLand Smart Greenhouse Simulator.

Usage examples:
  python3 -m simulator.main --mode demo --ticks 5 --interval 0.1
  python3 -m simulator.main --mode savings-report
  python3 -m simulator.main --mode stress-overheat
  python3 -m simulator.main --mode stress-offline
"""

import argparse
import json
import sys
import time
from typing import List, Optional

from .actuator_listener import ActuatorCommandListener
from .config import DEFAULT_CONFIG
from .energy_calculator import EnergyTariffCalculator
from .physics_engine import ClimatePhysicsEngine
from .stress_generator import StressTestGenerator
from .supabase_client import SupabaseRestBridge


def run_cli(argv: Optional[List[str]] = None) -> int:
    parser = argparse.ArgumentParser(
        description="GreenLand Greenhouse Microclimate Simulator & KZT Energy Optimizer"
    )
    parser.add_argument(
        "--mode",
        choices=[
            "demo",
            "live",
            "savings-report",
            "stress-overheat",
            "stress-drought",
            "stress-offline",
            "seed-history",
        ],
        default="demo",
        help="Simulation execution mode",
    )
    parser.add_argument(
        "--ticks",
        type=int,
        default=None,
        help="Number of cycles (default: 5 in demo, continuous in live mode)",
    )
    parser.add_argument(
        "--interval",
        type=float,
        default=None,
        help="Seconds between readings (default: 0.2 in demo, 15 in live mode)",
    )
    args = parser.parse_args(argv)

    config = DEFAULT_CONFIG
    if args.mode == "live" and not (
        config.supabase_url and config.supabase_service_role_key
    ):
        parser.error("Live mode needs SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY.")
    if args.ticks is not None and args.ticks < 1:
        parser.error("--ticks must be positive.")
    if args.interval is not None and args.interval <= 0:
        parser.error("--interval must be positive.")
    engine = ClimatePhysicsEngine(config=config, seed=42)
    calculator = EnergyTariffCalculator(config=config)
    stress = StressTestGenerator(physics_engine=engine, config=config)
    bridge = SupabaseRestBridge(
        config=config, offline_mode=(args.mode != "live")
    )
    listener = ActuatorCommandListener(
        physics_engine=engine,
        config=config,
        on_telemetry_feedback=bridge.insert_telemetry,
    )

    if args.mode == "savings-report":
        report = calculator.calculate_savings_report()
        print("🌱 [GreenLand Signature Feature] KZT Energy & Tariff Optimization Report:")
        print(json.dumps(report.to_dict(), indent=2, ensure_ascii=False))
        return 0

    if args.mode == "stress-overheat":
        reading = stress.trigger_overheat_spike(32.8)
        bridge.insert_telemetry(reading)
        print("🔥 [Scenario 2 - Overheat Alert] Critical telemetry injected:")
        print(json.dumps(reading.to_dict(), indent=2))
        rec = listener.handle_command("ventilation", True)
        print(
            f"🪟 [M3 Response] Ventilation activated in {rec.latency_seconds}s "
            f"(SLA <5s: {rec.within_sla}) -> New Temp: {rec.resulting_telemetry.air_temp} °C"
        )
        return 0

    if args.mode == "stress-drought":
        reading = stress.trigger_drought_deficit(24.5)
        bridge.insert_telemetry(reading)
        print("💧 [Scenario 4 - Soil Deficit] Drought telemetry injected:")
        print(json.dumps(reading.to_dict(), indent=2))
        rec = listener.handle_command("irrigation", True)
        print(
            f"💧 [M3/M4 Response] Drip irrigation activated in {rec.latency_seconds}s "
            f"-> Soil moisture: {rec.resulting_telemetry.soil_moisture}%"
        )
        return 0

    if args.mode == "stress-offline":
        result = stress.simulate_connection_blackout(stale_seconds=45.0)
        print(f"🛡️ [Scenario 5 / M8] {result.description}")
        print(json.dumps(result.telemetry_batch[0].to_dict(), indent=2))
        recovered = stress.restore_connection()
        print(f"✅ [M8 Recovery] Connection restored -> Temp: {recovered.air_temp} °C")
        return 0

    if args.mode == "seed-history":
        history = stress.generate_historical_series(days=7)
        for item in history:
            bridge.insert_telemetry(item)
        print(f"📊 [M6 History] Generated {len(history)} 7-day historical telemetry checkpoints.")
        return 0

    print(
        f"Starting GreenLand simulator (mode={args.mode}, greenhouse={config.greenhouse_id})"
    )
    if args.mode == "live":
        interval = args.interval or config.telemetry_interval_sec
        next_reading_at = time.monotonic()
        tick = 0
        try:
            while args.ticks is None or tick < args.ticks:
                remote_state = bridge.fetch_actuator_state()
                if remote_state is not None:
                    for record in listener.sync_from_remote_row(remote_state):
                        print(f"Applied {record.actuator_name}={record.new_state}", flush=True)
                if time.monotonic() >= next_reading_at:
                    reading = engine.step(dt_seconds=interval)
                    saved = bridge.insert_telemetry(reading)
                    tick += 1
                    if not saved:
                        print("Could not write telemetry to Supabase.", file=sys.stderr, flush=True)
                    next_reading_at = time.monotonic() + interval
                if args.ticks is None or tick < args.ticks:
                    time.sleep(config.actuator_poll_interval_sec)
        except KeyboardInterrupt:
            pass
        return 0

    ticks = args.ticks or 5
    interval = args.interval or 0.2
    for idx in range(ticks):
        reading = engine.step(dt_seconds=config.telemetry_interval_sec)
        bridge.insert_telemetry(reading)
        step_cost = calculator.estimate_step_cost_kzt(engine.actuators)
        print(
            f"[Tick {idx + 1}/{ticks}] "
            f"Temp={reading.air_temp}°C | Hum={reading.air_humidity}% | "
            f"Soil={reading.soil_moisture}% | Light={reading.light_level:.0f} Lux | "
            f"Load={step_cost['power_kw']} kW"
        )
        if idx < ticks - 1:
            time.sleep(interval)

    return 0


if __name__ == "__main__":
    sys.exit(run_cli())
