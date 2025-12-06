import 'dart:convert';

import '../../models/action_item.dart';
import '../../models/telemetry_reading.dart';
import '../../services/api_client.dart';
import '../../services/connectivity_service.dart';
import '../actions/actions_repository.dart';
import '../storage/key_value_storage.dart';

class PlanterRepository {
  PlanterRepository({
    required this.client,
    required this.storage,
    required this.connectivity,
    required this.localActions,
  });

  final ApiClient client;
  final KeyValueStorage storage;
  final ConnectivityService connectivity;
  final ActionsRepository localActions;

  Future<TelemetryReading> fetchState() async {
    if (await connectivity.hasConnection()) {
      final data = await client.get('/state');
      final reading = _stateFromJson(data);
      await _cacheState(reading);
      return reading;
    }
    final cached = await storage.read(PreferencesStorage.stateKey);
    if (cached != null) {
      try {
        final map = jsonDecode(cached) as Map<String, dynamic>;
        return TelemetryReading.fromJson(map);
      } catch (_) {}
    }
    return TelemetryReading.fallback();
  }

  Future<TelemetryReading> water(double amount) async {
    if (await connectivity.hasConnection()) {
      final data = await client.post(
        '/water',
        body: {'amount': amount},
        authorized: true,
      );
      final reading = _stateFromJson(data);
      await _cacheState(reading);
      return reading;
    }
    final fallback = TelemetryReading.fallback();
    await localActions.saveActions([
      ...await localActions.fetchActions(),
      ActionItem.create(title: 'Полив офлайн', note: '+$amount%'),
    ]);
    return fallback;
  }

  Future<List<ActionItem>> fetchHistory() async {
    if (await connectivity.hasConnection()) {
      final data = await client.get('/history');
      final items = _historyFromJson(data);
      final local = await localActions.fetchActions();
      if (local.isNotEmpty) items.insertAll(0, local);
      await storage.write(
        PreferencesStorage.historyKey,
        ActionItem.encodeList(items),
      );
      return items;
    }
    final cached = await storage.read(PreferencesStorage.historyKey);
    final local = await localActions.fetchActions();
    if (cached != null) {
      final history = ActionItem.decodeList(cached);
      return local.isNotEmpty ? [...local, ...history] : history;
    }
    return local;
  }

  TelemetryReading _stateFromJson(Map<String, dynamic> json) {
    try {
      return TelemetryReading.fromJson({
        'humidity': json['humidity'] ?? 0,
        'temperature': json['temperature'] ?? 0,
        'updated_at': json['updated_at'] ?? json['updatedAt'],
      });
    } catch (_) {
      return TelemetryReading.fallback();
    }
  }

  List<ActionItem> _historyFromJson(Map<String, dynamic> json) {
    final raw = json['items'];
    if (raw is! List) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(
          (e) => ActionItem(
            id: e['id'].toString(),
            title: e['event'] as String? ?? 'Подія',
            note: e['details'] as String? ?? '',
            createdAt:
                DateTime.tryParse((e['created_at'] as String?) ?? '') ??
                DateTime.now(),
          ),
        )
        .toList();
  }

  Future<void> _cacheState(TelemetryReading reading) async {
    await storage.write(
      PreferencesStorage.stateKey,
      jsonEncode({
        'humidity': reading.humidity,
        'temperature': reading.temperature,
        'updated_at': reading.updatedAt.toIso8601String(),
      }),
    );
  }
}
