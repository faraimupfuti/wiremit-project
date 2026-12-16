import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores small, non-sensitive preferences between app launches.
class AppSettings extends ChangeNotifier {
  static const _themeKey = 'theme_mode';
  static const _hideBalanceKey = 'hide_balance';

  ThemeMode _themeMode = ThemeMode.system;
  bool _hideBalance = false;
  bool _ready = false;

  ThemeMode get themeMode => _themeMode;
  bool get hideBalance => _hideBalance;
  bool get ready => _ready;

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final savedTheme = preferences.getString(_themeKey);
    _themeMode = switch (savedTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _hideBalance = preferences.getBool(_hideBalanceKey) ?? false;
    _ready = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeKey, value);
  }

  Future<void> setHideBalance(bool value) async {
    _hideBalance = value;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_hideBalanceKey, value);
  }
}
