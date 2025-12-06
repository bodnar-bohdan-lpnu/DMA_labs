import 'data/actions/actions_repository.dart';
import 'data/actions/local_actions_repository.dart';
import 'data/auth/auth_repository.dart';
import 'data/auth/hybrid_auth_repository.dart';
import 'data/auth/local_auth_repository.dart';
import 'data/planter/planter_repository.dart';
import 'data/storage/key_value_storage.dart';
import 'services/api_client.dart';
import 'services/connectivity_service.dart';
import 'services/mqtt_service.dart';

const String defaultApiBase = 'http://10.0.2.2:8000';

class AppDependencies {
  AppDependencies._({
    required this.storage,
    required this.authRepository,
    required this.actionsRepository,
    required this.planterRepository,
    required this.connectivity,
    required this.mqttService,
    required this.apiClient,
  });

  final PreferencesStorage storage;
  final AuthRepository authRepository;
  final ActionsRepository actionsRepository;
  final PlanterRepository planterRepository;
  final ConnectivityService connectivity;
  final MqttService mqttService;
  final ApiClient apiClient;

  static AppDependencies? _cached;

  static Future<AppDependencies> load() async {
    if (_cached != null) return _cached!;
    final storage = await PreferencesStorage.create();
    final connectivity = ConnectivityService();
    final apiClient = ApiClient(baseUrl: defaultApiBase, storage: storage);
    final actions = LocalActionsRepository(storage);
    final localAuth = LocalAuthRepository(storage);
    _cached = AppDependencies._(
      storage: storage,
      apiClient: apiClient,
      authRepository: HybridAuthRepository(
        remote: apiClient,
        local: localAuth,
        connectivity: connectivity,
        storage: storage,
      ),
      actionsRepository: actions,
      planterRepository: PlanterRepository(
        client: apiClient,
        storage: storage,
        connectivity: connectivity,
        localActions: actions,
      ),
      connectivity: connectivity,
      mqttService: MqttService(),
    );
    return _cached!;
  }
}
