import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static final SettingsService _instance = SettingsService._internal();

  factory SettingsService() => _instance;
  SettingsService._internal();

  static const String _doubleClickKey = 'double_click_enabled';
  static const String _ttsEnabledKey = 'tts_enabled';
  static const String _hapticsEnabledKey = 'haptics_enabled';

  Future<bool> isDoubleClickEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_doubleClickKey) ?? true;
  }

  Future<void> setDoubleClickEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_doubleClickKey, enabled);
  }

  Future<bool> isTTSEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_ttsEnabledKey) ?? true;
  }

  Future<void> setTTSEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_ttsEnabledKey, enabled);
  }

  Future<bool> isHapticsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hapticsEnabledKey) ?? true;
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticsEnabledKey, enabled);
  }
}