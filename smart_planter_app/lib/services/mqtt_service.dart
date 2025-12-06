import 'dart:async';
import 'dart:convert';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import '../models/telemetry_reading.dart';

class MqttService {
  final StreamController<TelemetryReading> _controller =
      StreamController.broadcast();
  MqttServerClient? _client;
  bool _connecting = false;

  Stream<TelemetryReading> get stream => _controller.stream;

  Future<void> connect() async {
    if (_connecting) return;
    _connecting = true;
    _client ??=
        MqttServerClient(
            'broker.hivemq.com',
            'planter_app_${DateTime.now().millisecondsSinceEpoch}',
          )
          ..logging(on: false)
          ..keepAlivePeriod = 20
          ..port = 1883;

    final message = MqttConnectMessage()
        .withClientIdentifier(_client!.clientIdentifier)
        .startClean()
        .withWillQos(MqttQos.atMostOnce);
    _client!.connectionMessage = message;

    try {
      await _client!.connect();
    } catch (_) {
      _connecting = false;
      _client?.disconnect();
      return;
    }

    if (_client!.connectionStatus?.state != MqttConnectionState.connected) {
      _connecting = false;
      return;
    }

    _client!.subscribe('smart/planter/state', MqttQos.atMostOnce);
    _client!.updates?.listen((messages) {
      final recMess = messages.first.payload as MqttPublishMessage;
      final payload = MqttPublishPayload.bytesToStringAsString(
        recMess.payload.message,
      );
      final reading = _parse(payload);
      if (reading != null) {
        _controller.add(reading);
      }
    });
    _connecting = false;
  }

  TelemetryReading? _parse(String payload) {
    try {
      final Map<String, dynamic> json =
          jsonDecode(payload) as Map<String, dynamic>;
      return TelemetryReading.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    _client?.disconnect();
    _controller.close();
  }
}
