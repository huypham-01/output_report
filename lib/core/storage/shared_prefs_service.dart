import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsService {
  final SharedPreferences _prefs;

  SharedPrefsService(this._prefs);

  static const String _keyToken = 'access_token';
  static const String _keyExpiresAt = 'expires_at';

  Future<void> saveAuthToken(String token, int expiresInSeconds) async {
    final expiresAt = DateTime.now().add(Duration(seconds: expiresInSeconds)).millisecondsSinceEpoch;
    await _prefs.setString(_keyToken, token);
    await _prefs.setInt(_keyExpiresAt, expiresAt);
  }

  String? getToken() {
    return _prefs.getString(_keyToken);
  }

  bool isTokenValid() {
    final token = _prefs.getString(_keyToken);
    final expiresAtMs = _prefs.getInt(_keyExpiresAt);
    if (token == null || expiresAtMs == null) return false;

    final expiresAt = DateTime.fromMillisecondsSinceEpoch(expiresAtMs);
    return DateTime.now().isBefore(expiresAt);
  }

  Future<void> clearAuth() async {
    await _prefs.remove(_keyToken);
    await _prefs.remove(_keyExpiresAt);
  }
}
