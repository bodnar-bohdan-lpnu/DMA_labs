import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../models/action_item.dart';
import '../../models/telemetry_reading.dart';
import '../../models/user_profile.dart';
import 'action_dialog.dart';
import 'home_view.dart';
part 'home_handlers.dart';

class HomeArgs {
  const HomeArgs({this.offline = false, this.autoLogin = false});

  final bool offline;
  final bool autoLogin;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const String route = '/home';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with HomeHandlers {
  late AppDependencies deps;
  final List<ActionItem> actions = [];
  TelemetryReading reading = TelemetryReading.fallback();
  UserProfile? user;
  HomeArgs args = const HomeArgs();
  bool loading = true;
  bool online = true;
  bool initialized = false;
  StreamSubscription<bool>? connectivitySub;
  StreamSubscription<TelemetryReading>? mqttSub;
  Future<TelemetryReading>? stateFuture;
  Future<List<ActionItem>>? historyFuture;
  Timer? refreshTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    final rawArgs = ModalRoute.of(context)?.settings.arguments;
    if (rawArgs is HomeArgs) args = rawArgs;
    initialized = true;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    stateFuture ??= deps.planterRepository.fetchState();
    historyFuture ??= deps.planterRepository.fetchHistory();
    return FutureBuilder<TelemetryReading>(
      future: stateFuture,
      builder: (context, stateSnap) {
        final currentReading = stateSnap.data ?? reading;
        if (stateSnap.hasData) reading = currentReading;
        return FutureBuilder<List<ActionItem>>(
          future: historyFuture,
          builder: (context, historySnap) {
            final items = historySnap.data ?? actions;
            if (historySnap.hasData) {
              actions
                ..clear()
                ..addAll(items);
            }
            return HomeView(
              user: user,
              online: online,
              reading: currentReading,
              actions: items,
              onWater: _water,
              onAddNote: () => _addAction(existing: null),
              onEdit: (item) => _addAction(existing: item),
              onDelete: _delete,
            );
          },
        );
      },
    );
  }
}
