import 'package:flutter/foundation.dart';
import '../models/alert.dart';
import '../models/reading.dart';
import '../models/sensor.dart';
import '../database/database_helper.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class AlertProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final NotificationService _notificationService = NotificationService.instance;
  List<FrostAlert> _alerts = [];
  bool _isLoading = false;

  List<FrostAlert> get alerts => _alerts;
  bool get isLoading => _isLoading;
  int get count => _alerts.length;
  int get unreadCount => _alerts.where((a) => !a.acknowledged).length;

  Future<void> loadAlerts({int? limit}) async {
    _isLoading = true;
    notifyListeners();
    _alerts = await _db.getAllAlerts(limit: limit);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createAlertFromReading(Reading reading, Sensor sensor) async {
    if (reading.riskLevel == AppConstants.alertNone) return false;
    final message = reading.riskLevel == AppConstants.alertHigh
        ? '¡ALERTA! Riesgo ALTO de helada en ${sensor.name}'
        : 'Precaución: Riesgo MODERADO de helada en ${sensor.name}';
    final alert = FrostAlert(
      sensorId: sensor.id ?? 0,
      sensorName: sensor.name,
      riskLevel: reading.riskLevel,
      temperature: reading.temperature,
      humidity: reading.ambientHumidity,
      message: message,
    );
    final id = await _db.insertAlert(alert);
    if (id > 0) {
      await _notificationService.showFrostAlert(alert.copyWith(id: id));
      await loadAlerts();
      return true;
    }
    return false;
  }

  Future<void> acknowledgeAlert(int id) async {
    await _db.acknowledgeAlert(id);
    await loadAlerts();
  }

  Future<bool> deleteAlert(int id) async {
    final result = await _db.deleteAlert(id);
    if (result > 0) {
      _alerts.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> processReadingForAlerts(Reading reading, Sensor sensor) async {
    if (reading.riskLevel != AppConstants.alertNone) {
      await createAlertFromReading(reading, sensor);
    }
  }
}
