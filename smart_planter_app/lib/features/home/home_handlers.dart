part of 'home_page.dart';

mixin HomeHandlers on State<HomePage> {
  AppDependencies get deps;
  set deps(AppDependencies value);
  List<ActionItem> get actions;
  TelemetryReading get reading;
  set reading(TelemetryReading value);
  UserProfile? get user;
  set user(UserProfile? value);
  HomeArgs get args;
  set args(HomeArgs value);
  bool get loading;
  set loading(bool value);
  bool get online;
  set online(bool value);
  bool get initialized;
  set initialized(bool value);
  StreamSubscription<bool>? get connectivitySub;
  set connectivitySub(StreamSubscription<bool>? value);
  StreamSubscription<TelemetryReading>? get mqttSub;
  set mqttSub(StreamSubscription<TelemetryReading>? value);
  Future<TelemetryReading>? get stateFuture;
  set stateFuture(Future<TelemetryReading>? value);
  Future<List<ActionItem>>? get historyFuture;
  set historyFuture(Future<List<ActionItem>>? value);
  Timer? get refreshTimer;
  set refreshTimer(Timer? value);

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
    _refreshData();
    refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _refreshData(),
    );
    if (args.offline) _notify('Офлайн режим: дані можуть бути неактуальні');
    _listenConnectivity();
    if (online) _connectMqtt();
  }

  void _listenConnectivity() {
    connectivitySub = deps.connectivity.changes.listen((isOnline) {
      if (!mounted || isOnline == online) return;
      setState(() => online = isOnline);
      _notify(isOnline ? 'Підключення відновлено' : 'Втрачено мережу');
      if (isOnline) {
        _refreshData();
        _connectMqtt();
      }
    });
  }

  Future<void> _connectMqtt() async {
    await deps.mqttService.connect();
    mqttSub ??= deps.mqttService.stream.listen((data) {
      if (!mounted) return;
      setState(() {
        reading = data;
        stateFuture = Future.value(data);
      });
    });
  }

  void _refreshData() {
    stateFuture = deps.planterRepository.fetchState();
    historyFuture = deps.planterRepository.fetchHistory();
    setState(() {});
  }

  Future<void> _water() async {
    final updated = await deps.planterRepository.water(8);
    setState(() {
      reading = updated;
      stateFuture = Future.value(updated);
    });
    _refreshData();
    _notify(
      online ? 'Полив відправлено на контролер' : 'Полив збережено офлайн',
    );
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
    _refreshData();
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
    refreshTimer?.cancel();
    super.dispose();
  }
}
