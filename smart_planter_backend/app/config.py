from dataclasses import dataclass


@dataclass
class Settings:
    db_url: str = "sqlite+aiosqlite:///./planter.db"
    decay_interval_seconds: int = 5
    decay_humidity_step: float = 1.0
    decay_temperature_step: float = 0.1
    min_humidity: float = 0.0
    max_humidity: float = 100.0
    mqtt_host: str = "broker.hivemq.com"
    mqtt_port: int = 1883
    mqtt_topic: str = "smart/planter/state"


settings = Settings()
