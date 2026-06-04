import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/reading.dart';
import '../models/alert.dart';
import '../utils/constants.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _notifications.initialize(settings);

    const androidDetails = AndroidNotificationDetails(
      'frost_alert_channel',
      'Alertas de Helada',
      channelDescription: 'Notificaciones del sistema FROST ALERT',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
          'frost_alert_channel',
          'Alertas de Helada',
          description: 'Notificaciones del sistema FROST ALERT',
          importance: Importance.high,
        ));
    await _notifications.show(0, '', '', details);
    _initialized = true;
  }

  Future<void> showFrostAlert(FrostAlert alert) async {
    await init();
    const androidDetails = AndroidNotificationDetails(
      'frost_alert_channel',
      'Alertas de Helada',
      channelDescription: 'Notificaciones de heladas',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const details = NotificationDetails(android: androidDetails);
    final title = alert.riskLevel == AppConstants.alertHigh
        ? '🚨 ALERTA DE HELADA'
        : '⚠️ PRECAUCIÓN';
    await _notifications.show(
      alert.id ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      alert.message,
      details,
    );
  }

  Future<void> showReading(Reading reading) async {
    await init();
    const androidDetails = AndroidNotificationDetails(
      'frost_reading_channel',
      'Lecturas de Sensores',
      channelDescription: 'Notificaciones de lecturas',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const details = NotificationDetails(android: androidDetails);
    await _notifications.show(
      reading.timestamp.millisecondsSinceEpoch ~/ 1000,
      'Nueva lectura registrada',
      'Temp: ${reading.temperature}°C  Hum: ${reading.ambientHumidity}%',
      details,
    );
  }
}
