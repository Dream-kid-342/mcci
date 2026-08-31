import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guards the hidden Admin area with a local PIN, and stores the shared
/// Supabase "admin key" used to authorise catalog writes.
///
/// The PIN never leaves the device. A wrong-PIN lockout slows brute force.
class AdminGateService {
  AdminGateService._(this._prefs);
  final SharedPreferences _prefs;

  static const _pinHashKey = 'admin_pin_hash';
  static const _pinSaltKey = 'admin_pin_salt';
  static const _adminKeyKey = 'admin_shared_key';
  static const _failCountKey = 'admin_fail_count';
  static const _lockUntilKey = 'admin_lock_until';

  /// Optional build-time reset code: `--dart-define=ADMIN_RESET_CODE=...`
  static const _resetCode =
      String.fromEnvironment('ADMIN_RESET_CODE', defaultValue: '');

  static Future<AdminGateService> create() async =>
      AdminGateService._(await SharedPreferences.getInstance());

  bool get hasPin => _prefs.containsKey(_pinHashKey);
  bool get hasAdminKey => (_prefs.getString(_adminKeyKey) ?? '').isNotEmpty;
  String get adminKey => _prefs.getString(_adminKeyKey) ?? '';

  Duration? get lockRemaining {
    final until = _prefs.getInt(_lockUntilKey);
    if (until == null) return null;
    final left =
        DateTime.fromMillisecondsSinceEpoch(until).difference(DateTime.now());
    return left.isNegative ? null : left;
  }

  String _hash(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt::$pin')).toString();

  Future<void> setPin(String pin) async {
    final salt = base64Url
        .encode(List<int>.generate(16, (_) => Random.secure().nextInt(256)));
    await _prefs.setString(_pinSaltKey, salt);
    await _prefs.setString(_pinHashKey, _hash(pin, salt));
    await _clearFailures();
  }

  Future<void> setAdminKey(String key) =>
      _prefs.setString(_adminKeyKey, key.trim());

  /// Returns true when the PIN matches. Applies lockout on repeated failure.
  Future<bool> verifyPin(String pin) async {
    if (lockRemaining != null) return false;
    final salt = _prefs.getString(_pinSaltKey) ?? '';
    final ok = _prefs.getString(_pinHashKey) == _hash(pin, salt);
    if (ok) {
      await _clearFailures();
      return true;
    }
    final fails = (_prefs.getInt(_failCountKey) ?? 0) + 1;
    await _prefs.setInt(_failCountKey, fails);
    if (fails >= 5) {
      await _prefs.setInt(
        _lockUntilKey,
        DateTime.now().add(const Duration(seconds: 60)).millisecondsSinceEpoch,
      );
      await _prefs.setInt(_failCountKey, 0);
    }
    return false;
  }

  bool resetWithCode(String code) =>
      _resetCode.isNotEmpty && code.trim() == _resetCode;

  Future<void> reset() async {
    for (final k in [_pinHashKey, _pinSaltKey, _failCountKey, _lockUntilKey]) {
      await _prefs.remove(k);
    }
  }

  Future<void> _clearFailures() async {
    await _prefs.remove(_failCountKey);
    await _prefs.remove(_lockUntilKey);
  }
}
