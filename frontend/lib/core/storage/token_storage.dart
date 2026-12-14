import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// تخزين آمن لرموز الدخول والتحديث (مع استخدام SharedPreferences على الويب لتفادي قيود WebCrypto)
class TokenStorage {
  static const _accessKey = 'saerli_access_token';
  static const _refreshKey = 'saerli_refresh_token';

  final FlutterSecureStorage _storage;
  final SharedPreferences? _prefs;

  TokenStorage({
    FlutterSecureStorage? storage,
    SharedPreferences? prefs,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        _prefs = prefs;

  Future<SharedPreferences> _getPrefs() async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    if (kIsWeb) {
      final prefs = await _getPrefs();
      await Future.wait([
        prefs.setString(_accessKey, accessToken),
        prefs.setString(_refreshKey, refreshToken),
      ]);
      return;
    }
    await Future.wait([
      _storage.write(key: _accessKey, value: accessToken),
      _storage.write(key: _refreshKey, value: refreshToken),
    ]);
  }

  Future<void> saveAccessToken(String accessToken) async {
    if (kIsWeb) {
      final prefs = await _getPrefs();
      await prefs.setString(_accessKey, accessToken);
      return;
    }
    await _storage.write(key: _accessKey, value: accessToken);
  }

  Future<String?> getAccessToken() async {
    if (kIsWeb) {
      final prefs = await _getPrefs();
      return prefs.getString(_accessKey);
    }
    return _storage.read(key: _accessKey);
  }

  Future<String?> getRefreshToken() async {
    if (kIsWeb) {
      final prefs = await _getPrefs();
      return prefs.getString(_refreshKey);
    }
    return _storage.read(key: _refreshKey);
  }

  Future<void> clearTokens() async {
    if (kIsWeb) {
      final prefs = await _getPrefs();
      await Future.wait([
        prefs.remove(_accessKey),
        prefs.remove(_refreshKey),
      ]);
      return;
    }
    await Future.wait([
      _storage.delete(key: _accessKey),
      _storage.delete(key: _refreshKey),
    ]);
  }
}
