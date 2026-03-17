import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsProvider with ChangeNotifier {
  static const String _themeModeKey = 'app_theme_mode';
  static const String _hotlineKey = 'app_hotline_number';
  static const String _notificationsKey = 'app_notifications_enabled';
  static const String _stealthModeKey = 'app_stealth_mode_enabled';
  static const String _hideSensitiveContentKey = 'app_hide_sensitive_content';
  static const String _quickExitKey = 'app_quick_exit_enabled';

  ThemeMode _themeMode = ThemeMode.system;
  String _hotlineNumber = '119';
  bool _notificationsEnabled = true;
  bool _stealthModeEnabled = false;
  bool _hideSensitiveContent = false;
  bool _quickExitEnabled = true;

  ThemeMode get themeMode => _themeMode;
  String get hotlineNumber => _hotlineNumber;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get stealthModeEnabled => _stealthModeEnabled;
  bool get hideSensitiveContent => _hideSensitiveContent;
  bool get quickExitEnabled => _quickExitEnabled;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final storedTheme = prefs.getString(_themeModeKey) ?? 'system';
    _themeMode = _themeFromString(storedTheme);
    _hotlineNumber = prefs.getString(_hotlineKey) ?? '119';
    _notificationsEnabled = prefs.getBool(_notificationsKey) ?? true;
    _stealthModeEnabled = prefs.getBool(_stealthModeKey) ?? false;
    _hideSensitiveContent = prefs.getBool(_hideSensitiveContentKey) ?? false;
    _quickExitEnabled = prefs.getBool(_quickExitKey) ?? true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, _themeToString(mode));
    notifyListeners();
  }

  Future<void> setHotlineNumber(String hotline) async {
    _hotlineNumber = hotline;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_hotlineKey, hotline);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
    notifyListeners();
  }

  Future<void> setStealthModeEnabled(bool enabled) async {
    _stealthModeEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_stealthModeKey, enabled);
    notifyListeners();
  }

  Future<void> setHideSensitiveContent(bool enabled) async {
    _hideSensitiveContent = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hideSensitiveContentKey, enabled);
    notifyListeners();
  }

  Future<void> setQuickExitEnabled(bool enabled) async {
    _quickExitEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_quickExitKey, enabled);
    notifyListeners();
  }

  String _themeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  ThemeMode _themeFromString(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
