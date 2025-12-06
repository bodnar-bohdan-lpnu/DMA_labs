import 'package:shared_preferences/shared_preferences.dart';

abstract class KeyValueStorage {
  Future<void> write(String key, String value);
  Future<String?> read(String key);
  Future<void> delete(String key);
}

class PreferencesStorage implements KeyValueStorage {
  PreferencesStorage._(this._prefs);

  final SharedPreferences _prefs;

  static const String userKey = 'user_profile';
  static const String sessionKey = 'session_email';
  static const String actionsKey = 'actions';
  static const String tokenKey = 'api_token';
  static const String stateKey = 'cached_state';
  static const String historyKey = 'cached_history';

  static Future<PreferencesStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesStorage._(prefs);
  }

  @override
  Future<void> write(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  Future<String?> read(String key) async {
    return _prefs.getString(key);
  }

  @override
  Future<void> delete(String key) async {
    await _prefs.remove(key);
  }
}
