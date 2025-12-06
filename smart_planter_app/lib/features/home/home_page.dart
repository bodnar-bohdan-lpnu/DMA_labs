import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../models/action_item.dart';
import '../../models/telemetry_reading.dart';
import '../../models/user_profile.dart';
import 'action_dialog.dart';
import 'home_view.dart';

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

class _HomePageState extends State<HomePage> {
  late final AppDependencies deps;
  final List<ActionItem> actions = [];
  TelemetryReading reading = TelemetryReading.fallback();
  UserProfile? user;
  HomeArgs args = const HomeArgs();
  bool loading = true;
  bool online = true;
  bool initialized = false;
  StreamSubscription<bool>? connectivitySub;
  StreamSubscription<TelemetryReading>? mqttSub;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    final rawArgs = ModalRoute.of(context)?.settings.arguments;
    if (rawArgs is HomeArgs) args = rawArgs;
    initialized = true;
    _load();
  }

  Future<void> _load() async {
    deps = await AppDependencies.load();
    final hasNet = await deps.connectivity.hasConnection();
    final savedActions = await deps.actionsRepository.fetchActions();
    final savedUser = await deps.authRepository.currentUser();
    if (!mounted) return;
    setState(() {
      user = savedUser;
      actions
        ..clear()
        ..addAll(savedActions);
      online = args.offline ? false : hasNet;
      loading = false;
    });
    if (args.offline) _notify('Офлайн режим: дані можуть бути неактуальні');
    _listenConnectivity();
    if (online) _connectMqtt();
  }

  void _listenConnectivity() {
    connectivitySub = deps.connectivity.changes.listen((isOnline) {
      if (!mounted || isOnline == online) return;
      setState(() => online = isOnline);
      _notify(isOnline ? 'Підключення відновлено' : 'Втрачено мережу');
      if (isOnline) _connectMqtt();
    });
  }

  Future<void> _connectMqtt() async {
    await deps.mqttService.connect();
    mqttSub ??= deps.mqttService.stream.listen((data) {
      if (!mounted) return;
      setState(() => reading = data);
    });
  }

  Future<void> _addAction({ActionItem? existing}) async {
    final result = await showActionDialog(context, existing: existing);
    if (result == null) return;
    setState(() {
      if (existing != null) {
        final index = actions.indexWhere((a) => a.id == existing.id);
        if (index != -1) actions[index] = result;
      } else {
        actions.insert(0, result);
      }
    });
    await deps.actionsRepository.saveActions(actions);
  }

  Future<void> _delete(ActionItem item) async {
    setState(() => actions.removeWhere((e) => e.id == item.id));
    await deps.actionsRepository.saveActions(actions);
  }

  void _notify(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    connectivitySub?.cancel();
    mqttSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return HomeView(
      user: user,
      online: online,
      reading: reading,
      actions: actions,
      onWater: () => _addAction(),
      onAddNote: () => _addAction(existing: null),
      onEdit: (item) => _addAction(existing: item),
      onDelete: _delete,
    );
  }
}
