import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide light/dark/system theme selection, persisted on the device.
class ThemeController extends ChangeNotifier {
  ThemeController._(this._prefs) {
    final raw = _prefs.getString(_key);
    _mode = switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static const _key = 'theme_mode';
  final SharedPreferences _prefs;
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  static Future<ThemeController> create() async =>
      ThemeController._(await SharedPreferences.getInstance());

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await _prefs.setString(_key, mode.name);
  }

  /// Cycle light -> dark -> system, handy for a single toolbar button.
  Future<void> toggle(BuildContext context) {
    final isDark = switch (_mode) {
      ThemeMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
      ThemeMode.dark => true,
      ThemeMode.light => false,
    };
    return setMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }
}

/// Exposes shared singletons to the widget tree.
class AppScope extends InheritedNotifier<ThemeController> {
  const AppScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.notifier!;
  }
}
