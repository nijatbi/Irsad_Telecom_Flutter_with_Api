import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:network_info_plus/network_info_plus.dart';

class Authservices {
  static const _storage = FlutterSecureStorage();
  static const _key = "token";
  static const _time = 'time';

  static Future<void> saveToken(String token) async {
    final expiry = DateTime.now().add(const Duration(hours: 1));
    await _storage.write(key: _key, value: token);
    await _storage.write(key: _time, value: expiry.toIso8601String());
  }

  static Future<String?> getToken() async {
    final token = await _storage.read(key: _key);
    final expiryString = await _storage.read(key: _time);
    if (token == null || expiryString == null) {
      return null;
    }

    final expiry = DateTime.parse(expiryString);

    if (DateTime.now().isAfter(expiry)) {
      await deleteToken();
      return null;
    }
    print(token);
    return token;
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: _key);
    await _storage.delete(key: _time);
  }
}
