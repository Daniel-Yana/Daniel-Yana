import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class SettingsProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  int _updateFrequency = AppConstants.defaultUpdateFrequency;
  bool _bluetoothEnabled = false;
  bool _wifiEnabled = true;
  String _apiUrl = AppConstants.defaultApiUrl;

  bool get isDarkMode => _isDarkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  int get updateFrequency => _updateFrequency;
  bool get bluetoothEnabled => _bluetoothEnabled;
  bool get wifiEnabled => _wifiEnabled;
  String get apiUrl => _apiUrl;

  ThemeMode get themeMode =>
      _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(AppConstants.prefDarkMode) ?? false;
    _notificationsEnabled =
        prefs.getBool(AppConstants.prefNotifications) ?? true;
    _updateFrequency =
        prefs.getInt(AppConstants.prefUpdateFreq) ?? AppConstants.defaultUpdateFrequency;
    _bluetoothEnabled = prefs.getBool(AppConstants.prefBluetooth) ?? false;
    _wifiEnabled = prefs.getBool(AppConstants.prefWifi) ?? true;
    _apiUrl = prefs.getString(AppConstants.prefApiUrl) ?? AppConstants.defaultApiUrl;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefDarkMode, value);
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    _notificationsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefNotifications, value);
    notifyListeners();
  }

  Future<void> setUpdateFrequency(int seconds) async {
    _updateFrequency = seconds;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefUpdateFreq, seconds);
    notifyListeners();
  }

  Future<void> setBluetooth(bool value) async {
    _bluetoothEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefBluetooth, value);
    notifyListeners();
  }

  Future<void> setWifi(bool value) async {
    _wifiEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefWifi, value);
    notifyListeners();
  }

  Future<void> setApiUrl(String url) async {
    _apiUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefApiUrl, url);
    notifyListeners();
  }
}
