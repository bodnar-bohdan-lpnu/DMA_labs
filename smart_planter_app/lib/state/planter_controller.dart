import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/action_item.dart';
import '../models/telemetry_reading.dart';
import '../providers.dart';
import '../services/connectivity_service.dart';
import '../services/mqtt_service.dart';
import '../data/planter/planter_repository.dart';
import '../data/actions/actions_repository.dart';

class PlanterState {
  const PlanterState({
    required this.reading,
    required this.history,
    required this.loading,
    required this.online,
  });

  final TelemetryReading reading;
  final List<ActionItem> history;
  final bool loading;
  final bool online;

  factory PlanterState.initial() => PlanterState(
    reading: TelemetryReading.fallback(),
    history: const [],
    loading: true,
    online: true,
  );

  PlanterState copyWith({
    TelemetryReading? reading,
    List<ActionItem>? history,
    bool? loading,
    bool? online,
  }) {
    return PlanterState(
      reading: reading ?? this.reading,
      history: history ?? this.history,
      loading: loading ?? this.loading,
      online: online ?? this.online,
    );
  }
}

class PlanterController extends StateNotifier<PlanterState> {
  PlanterController(this.ref, {bool start = true})
    : super(PlanterState.initial()) {
    if (start) _init();
  }

  final Ref ref;
  Timer? _timer;
  StreamSubscription<bool>? _connSub;
  StreamSubscription<TelemetryReading>? _mqttSub;

  PlanterRepository get _repo => ref.read(depsProvider).planterRepository;
  ConnectivityService get _connectivity => ref.read(depsProvider).connectivity;
  MqttService get _mqtt => ref.read(depsProvider).mqttService;
  ActionsRepository get _actions => ref.read(depsProvider).actionsRepository;

  Future<void> _init() async {
    await refresh();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => refresh());
    _connSub = _connectivity.changes.listen((isOnline) {
      state = state.copyWith(online: isOnline);
      if (isOnline) refresh();
    });
    _mqttSub = _mqtt.stream.listen(
      (data) => state = state.copyWith(reading: data),
    );
    await _mqtt.connect();
    ref.onDispose(() {
      _timer?.cancel();
      _connSub?.cancel();
      _mqttSub?.cancel();
    });
  }

  Future<void> refresh() async {
    final online = await _connectivity.hasConnection();
    final reading = await _repo.fetchState();
    final history = await _repo.fetchHistory();
    state = state.copyWith(
      reading: reading,
      history: history,
      loading: false,
      online: online,
    );
  }

  Future<void> water() async {
    final reading = await _repo.water();
    final history = await _repo.fetchHistory();
    state = state.copyWith(reading: reading, history: history);
  }

  Future<void> heat() async {
    final reading = await _repo.heat();
    final history = await _repo.fetchHistory();
    state = state.copyWith(reading: reading, history: history);
  }

  Future<void> addNote(String title, String note) async {
    final item = ActionItem.create(title: title, note: note);
    final updated = [item, ...state.history];
    state = state.copyWith(history: updated);
    await _actions.saveActions(updated);
  }

  Future<void> editNote(ActionItem updatedItem) async {
    final updated = state.history
        .map((e) => e.id == updatedItem.id ? updatedItem : e)
        .toList();
    state = state.copyWith(history: updated);
    await _actions.saveActions(updated);
  }

  Future<void> deleteNote(String id) async {
    final updated = state.history.where((e) => e.id != id).toList();
    state = state.copyWith(history: updated);
    await _actions.saveActions(updated);
  }
}

final planterProvider = StateNotifierProvider<PlanterController, PlanterState>(
  (ref) => PlanterController(ref),
);
