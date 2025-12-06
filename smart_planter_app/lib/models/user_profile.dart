import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.passwordHash,
  });

  final String name;
  final String email;
  final String passwordHash;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String,
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
  };

  static String hashPassword(String raw) {
    final bytes = utf8.encode(raw);
    return crypto.sha256.convert(bytes).toString();
  }

  bool matches(String rawPassword) {
    return hashPassword(rawPassword) == passwordHash;
  }
}
