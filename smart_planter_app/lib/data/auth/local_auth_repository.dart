import 'dart:convert';

import '../../models/user_profile.dart';
import '../storage/key_value_storage.dart';
import 'auth_repository.dart';

class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this.storage);

  final KeyValueStorage storage;

  @override
  Future<UserProfile?> currentUser() async {
    final raw = await storage.read(PreferencesStorage.userKey);
    if (raw == null) return null;
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return UserProfile.fromJson(decoded);
  }

  @override
  Future<UserProfile?> login({
    required String email,
    required String password,
  }) async {
    final stored = await currentUser();
    if (stored == null) return null;
    if (stored.email != email) return null;
    if (!stored.matches(password)) return null;
    await storage.write(PreferencesStorage.sessionKey, stored.email);
    return stored;
  }

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final existing = await currentUser();
    if (existing != null && existing.email == email) {
      throw StateError('Користувач вже існує');
    }
    final user = UserProfile(
      name: name,
      email: email,
      passwordHash: UserProfile.hashPassword(password),
    );
    await storage.write(PreferencesStorage.userKey, jsonEncode(user.toJson()));
    await storage.write(PreferencesStorage.sessionKey, user.email);
    return user;
  }

  @override
  Future<bool> hasSession() async {
    final session = await storage.read(PreferencesStorage.sessionKey);
    return session != null && session.isNotEmpty;
  }

  @override
  Future<void> logout() async {
    await storage.delete(PreferencesStorage.sessionKey);
  }
}
