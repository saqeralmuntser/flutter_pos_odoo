import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/app_config.dart';

class SettingsProvider extends ChangeNotifier {
  late SharedPreferences _prefs;
  bool _initialized = false;

  bool _darkMode = false;
  String _language = 'en';
  bool _soundEnabled = true;
  bool _autoSync = true;
  int _syncInterval = AppConfig.syncIntervalMinutes;

  bool get darkMode => _darkMode;
  String get language => _language;
  bool get soundEnabled => _soundEnabled;
  bool get autoSync => _autoSync;
  int get syncInterval => _syncInterval;
  bool get initialized => _initialized;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _prefs = await SharedPreferences.getInstance();
    _darkMode = _prefs.getBool('darkMode') ?? false;
    _language = _prefs.getString('language') ?? 'en';
    _soundEnabled = _prefs.getBool('soundEnabled') ?? true;
    _autoSync = _prefs.getBool('autoSync') ?? true;
    _syncInterval = _prefs.getInt('syncInterval') ?? AppConfig.syncIntervalMinutes;
    _initialized = true;
    notifyListeners();
  }

  Future<void> setDarkMode(bool v) async {
    _darkMode = v;
    await _prefs.setBool('darkMode', v);
    notifyListeners();
  }
}
