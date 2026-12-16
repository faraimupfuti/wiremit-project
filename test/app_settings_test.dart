import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiremit_flutter_practical/core/settings/app_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loads system theme and visible balance by default', () async {
    final settings = AppSettings();
    await settings.load();
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.hideBalance, isFalse);
  });

  test('persists theme and balance visibility', () async {
    final settings = AppSettings();
    await settings.setThemeMode(ThemeMode.dark);
    await settings.setHideBalance(true);

    final restored = AppSettings();
    await restored.load();
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.hideBalance, isTrue);
  });
}
