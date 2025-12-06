import 'dart:convert';

import '../../models/user_profile.dart';
import '../../services/api_client.dart';
import '../../services/connectivity_service.dart';
import '../storage/key_value_storage.dart';
import 'auth_repository.dart';
import 'local_auth_repository.dart';

class HybridAuthRepository implements AuthRepository {
  HybridAuthRepository({
    required this.remote,
    required this.local,
    required this.connectivity,
    required this.storage,
  });

  final ApiClient remote;
  final LocalAuthRepository local;
  final ConnectivityService connectivity;
  final KeyValueStorage storage;

  @override
  Future<UserProfile?> currentUser() => local.currentUser();

  @override
  Future<UserProfile?> login({
    required String email,
    required String password,
  }) async {
    if (await connectivity.hasConnection()) {
      final response = await remote.post(
        '/auth/login',
        body: {'email': email, 'password': password},
      );
      final token = response['token'] as String?;
      final name = response['user_name'] as String?;
      final userEmail = response['email'] as String?;
      if (token != null && name != null && userEmail != null) {
        final user = UserProfile(
          name: name,
          email: userEmail,
          passwordHash: UserProfile.hashPassword(password),
        );
        await _persist(user, token);
        return user;
      }
    }
    return local.login(email: email, password: password);
  }

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (await connectivity.hasConnection()) {
      final response = await remote.post(
        '/auth/register',
        body: {'name': name, 'email': email, 'password': password},
      );
      final token = response['token'] as String?;
      if (token != null) {
        final user = UserProfile(
          name: response['user_name'] as String? ?? name,
          email: response['email'] as String? ?? email,
          passwordHash: UserProfile.hashPassword(password),
        );
        await _persist(user, token);
        return user;
      }
    }
    return local.register(name: name, email: email, password: password);
  }

  Future<void> _persist(UserProfile user, String token) async {
    await storage.write(PreferencesStorage.userKey, jsonEncode(user.toJson()));
    await storage.write(PreferencesStorage.sessionKey, user.email);
    await storage.write(PreferencesStorage.tokenKey, token);
  }

  @override
  Future<bool> hasSession() async {
    final token = await storage.read(PreferencesStorage.tokenKey);
    final session = await storage.read(PreferencesStorage.sessionKey);
    return (token != null && token.isNotEmpty) ||
        (session != null && session.isNotEmpty);
  }

  @override
  Future<void> logout() async {
    await storage.delete(PreferencesStorage.sessionKey);
    await storage.delete(PreferencesStorage.tokenKey);
  }
}
