import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  Stream<bool> get changes => _connectivity.onConnectivityChanged.map(_map);

  Future<bool> hasConnection() async {
    final status = await _connectivity.checkConnectivity();
    return _map(status);
  }

  bool _map(dynamic result) {
    if (result is List<ConnectivityResult>) {
      return result.any(_isOnline);
    }
    if (result is ConnectivityResult) {
      return _isOnline(result);
    }
    return false;
  }

  bool _isOnline(ConnectivityResult result) =>
      result != ConnectivityResult.none;
}
