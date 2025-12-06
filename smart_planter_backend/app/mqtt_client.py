import json
from typing import Optional

import paho.mqtt.client as mqtt

from .config import settings
from .models import PlantState


class MqttPublisher:
    def __init__(self) -> None:
        self._client: Optional[mqtt.Client] = None

    def connect(self) -> None:
        if self._client:
            return
        client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
        try:
            client.connect(settings.mqtt_host, settings.mqtt_port, 60)
            client.loop_start()
            self._client = client
        except Exception:
            self._client = None

    def publish_state(self, state: PlantState) -> None:
        if not self._client:
            self.connect()
        if not self._client:
            return
        payload = json.dumps(
            {
                "humidity": state.humidity,
                "temperature": state.temperature,
                "updated_at": state.updated_at.isoformat(),
            }
        )
        try:
            self._client.publish(settings.mqtt_topic, payload, qos=0, retain=False)
        except Exception:
            pass
