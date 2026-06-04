import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryDark = Color(0xFF1B5E20);
  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryLight = Color(0xFF66BB6A);
  static const Color accent = Color(0xFF81C784);
  static const Color background = Color(0xFFF5F7F5);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1B1B1B);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color grayLight = Color(0xFFE8EDE8);
  static const Color grayMedium = Color(0xFFB0BEC5);
  static const Color danger = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFF57C00);
  static const Color success = Color(0xFF388E3C);
  static const Color info = Color(0xFF1976D2);
  static const Color frost = Color(0xFF0288D1);

  static const Color darkBg = Color(0xFF0F1419);
  static const Color darkSurface = Color(0xFF1A2025);
  static const Color darkCard = Color(0xFF252D33);
}

class AppConstants {
  static const String appName = 'FROST ALERT';
  static const String appVersion = '1.0.0';
  static const String dbName = 'frost_alert.db';
  static const int dbVersion = 1;

  static const String prefUserId = 'user_id';
  static const String prefUsername = 'username';
  static const String prefDarkMode = 'dark_mode';
  static const String prefNotifications = 'notifications_enabled';
  static const String prefUpdateFreq = 'update_frequency';
  static const String prefBluetooth = 'bluetooth_enabled';
  static const String prefWifi = 'wifi_enabled';
  static const String prefApiUrl = 'api_url';

  static const int defaultUpdateFrequency = 30;
  static const String defaultApiUrl = 'http://192.168.1.100:8080/api';

  static const double frostHighTemp = 2.0;
  static const double frostModerateTemp = 5.0;
  static const double frostHighHumidity = 70.0;

  static const int alertHigh = 3;
  static const int alertModerate = 2;
  static const int alertNone = 1;
}
