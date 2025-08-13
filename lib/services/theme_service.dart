import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends ChangeNotifier {
  static const _themeKey = 'themeMode';
  ThemeMode _themeMode = ThemeMode.system;

  ThemeService() {
    _loadThemeFromPrefs();
  }

  ThemeMode get themeMode => _themeMode;

  Future<void> _loadThemeFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString(_themeKey);
    if (theme == 'light') {
      _themeMode = ThemeMode.light;
    } else if (theme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    if (_themeMode == ThemeMode.light) {
      _themeMode = ThemeMode.dark;
      await prefs.setString(_themeKey, 'dark');
    } else {
      _themeMode = ThemeMode.light;
      await prefs.setString(_themeKey, 'light');
    }
    notifyListeners();
  }
}
