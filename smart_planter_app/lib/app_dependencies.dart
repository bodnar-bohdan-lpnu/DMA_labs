import 'data/actions/actions_repository.dart';
import 'data/actions/local_actions_repository.dart';
import 'data/auth/auth_repository.dart';
import 'data/auth/local_auth_repository.dart';
import 'data/storage/key_value_storage.dart';
import 'services/connectivity_service.dart';
import 'services/mqtt_service.dart';

class AppDependencies {
  AppDependencies._({
    required this.storage,
    required this.authRepository,
    required this.actionsRepository,
    required this.connectivity,
    required this.mqttService,
  });

  final PreferencesStorage storage;
  final AuthRepository authRepository;
  final ActionsRepository actionsRepository;
  final ConnectivityService connectivity;
  final MqttService mqttService;

  static AppDependencies? _cached;

  static Future<AppDependencies> load() async {
    if (_cached != null) return _cached!;
    final storage = await PreferencesStorage.create();
    _cached = AppDependencies._(
      storage: storage,
      authRepository: LocalAuthRepository(storage),
      actionsRepository: LocalActionsRepository(storage),
      connectivity: ConnectivityService(),
      mqttService: MqttService(),
    );
    return _cached!;
  }
}
