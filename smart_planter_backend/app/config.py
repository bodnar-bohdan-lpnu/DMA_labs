from dataclasses import dataclass


@dataclass
class Settings:
    db_url: str = "sqlite+aiosqlite:///./planter.db"
    decay_interval_seconds: int = 5
    decay_humidity_step: float = 1.0
    decay_temperature_step: float = 0.1
    manual_water_step: float = 8.0
    manual_heat_step: float = 1.0
    min_humidity: float = 0.0
    maintain_min_humidity: float = 20.0
    maintain_min_temperature: float = 15.0
    max_humidity: float = 100.0
    max_temperature: float = 35.0
    mqtt_host: str = "broker.hivemq.com"
    mqtt_port: int = 1883
    mqtt_topic: str = "smart/planter/state"


settings = Settings()
