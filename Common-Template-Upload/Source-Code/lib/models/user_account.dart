import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// A locally stored user account (no server required).
class UserAccount {
  final String id;
  final String name;
  final String email;
  final String salt;
  final String passwordHash;
  final DateTime createdAt;

  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.salt,
    required this.passwordHash,
    required this.createdAt,
  });

  static String generateSalt() {
    final Random random = Random.secure();
    return List<int>.generate(16, (_) => random.nextInt(256))
        .map((int byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  static String hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  factory UserAccount.create({
    required String name,
    required String email,
    required String password,
  }) {
    final String salt = generateSalt();
    return UserAccount(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}_${salt.substring(0, 6)}',
      name: name.trim(),
      email: email.trim().toLowerCase(),
      salt: salt,
      passwordHash: hashPassword(password, salt),
      createdAt: DateTime.now(),
    );
  }

  bool verifyPassword(String password) => hashPassword(password, salt) == passwordHash;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'email': email,
        'salt': salt,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        salt: json['salt'] as String,
        passwordHash: json['passwordHash'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
