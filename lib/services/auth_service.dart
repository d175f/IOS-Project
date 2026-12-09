import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user.dart';
import '../utils/constants.dart';
import 'json_storage_service.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({
    required JsonStorageService storage,
    FlutterSecureStorage? secureStorage,
    this.iterations = AppConstants.passwordIterations,
  }) : _storage = storage,
       _secure = secureStorage ?? const FlutterSecureStorage();

  final JsonStorageService _storage;
  final FlutterSecureStorage _secure;
  final int iterations;
  final Random _random = Random.secure();

  Future<List<User>> loadAccounts() async {
    final Object? json = await _storage.read(AppConstants.accountsFile);
    if (json is! List) return <User>[];
    final List<User> users = <User>[];
    for (final Object? item in json) {
      users.add(User.fromJson(item! as Map<String, dynamic>));
    }
    return users;
  }

  Future<void> _saveAccounts(List<User> users) => _storage.write(
    AppConstants.accountsFile,
    users.map((User u) => u.toJson()).toList(),
  );

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    final List<User> users = await loadAccounts();
    for (final User u in users) {
      if (u.email == normalizedEmail) {
        throw const AuthException('An account with this email already exists.');
      }
    }

    final User user = User(
      id: _randomId(),
      name: name.trim(),
      email: normalizedEmail,
      createdAt: DateTime.now(),
    );
    final List<int> salt = _randomBytes(16);
    final List<int> hash = await _hashPassword(password, salt);
    await _secure.write(
      key: _passwordKey(user.id),
      value: jsonEncode(<String, dynamic>{
        'salt': base64Encode(salt),
        'hash': base64Encode(hash),
        'iterations': iterations,
      }),
    );
    await _saveAccounts(<User>[...users, user]);
    return user;
  }

  Future<User> login({required String email, required String password}) async {
    final String normalizedEmail = email.trim().toLowerCase();
    const AuthException wrongCredentials = AuthException(
      'Incorrect email or password.',
    );

    User? user;
    for (final User u in await loadAccounts()) {
      if (u.email == normalizedEmail) user = u;
    }
    if (user == null) throw wrongCredentials;

    final String? saved = await _secure.read(key: _passwordKey(user.id));
    if (saved == null) throw wrongCredentials;
    final Map<String, dynamic> record =
        jsonDecode(saved) as Map<String, dynamic>;
    final List<int> salt = base64Decode(record['salt'] as String);
    final List<int> expected = base64Decode(record['hash'] as String);
    final int savedIterations = (record['iterations'] as num).toInt();

    final List<int> actual = await _hashPassword(
      password,
      salt,
      iterations: savedIterations,
    );
    if (!_sameBytes(actual, expected)) throw wrongCredentials;
    return user;
  }

  Future<User> updateName(User user, String name) async {
    final User updated = user.copyWith(name: name.trim());
    final List<User> users = await loadAccounts();
    await _saveAccounts(
      users.map((User u) => u.id == user.id ? updated : u).toList(),
    );
    return updated;
  }

  Future<void> saveSession(String userId) => _storage.write(
    AppConstants.sessionFile,
    <String, dynamic>{'userId': userId},
  );

  Future<void> clearSession() => _storage.delete(AppConstants.sessionFile);

  Future<User?> restoreSession() async {
    final Object? json = await _storage.read(AppConstants.sessionFile);
    if (json is! Map<String, dynamic>) return null;
    final Object? userId = json['userId'];
    for (final User u in await loadAccounts()) {
      if (u.id == userId) return u;
    }
    return null;
  }

  Future<List<int>> _hashPassword(
    String password,
    List<int> salt, {
    int? iterations,
  }) async {
    final Pbkdf2 pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations ?? this.iterations,
      bits: 256,
    );
    final SecretKey key = await pbkdf2.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
    return key.extractBytes();
  }

  String _passwordKey(String userId) => 'password_$userId';

  List<int> _randomBytes(int length) =>
      List<int>.generate(length, (_) => _random.nextInt(256));

  String _randomId() {
    final StringBuffer id = StringBuffer('u');
    for (final int b in _randomBytes(6)) {
      id.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return id.toString();
  }

  bool _sameBytes(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
