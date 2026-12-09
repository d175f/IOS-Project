import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecurePinService {
  SecurePinService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  String _key(String userId) => 'booking_pin_$userId';

  Future<bool> hasPin(String userId) async =>
      (await _storage.read(key: _key(userId))) != null;

  Future<void> savePin(String userId, String pin) =>
      _storage.write(key: _key(userId), value: pin);

  Future<bool> verifyPin(String userId, String input) async {
    final String? saved = await _storage.read(key: _key(userId));
    return saved != null && saved == input;
  }

  Future<void> removePin(String userId) => _storage.delete(key: _key(userId));

  static bool isValidFormat(String pin) => RegExp(r'^\d{4}$').hasMatch(pin);
}
