import 'package:flutter/foundation.dart';
import '../models/sensor.dart';
import '../database/database_helper.dart';

class SensorProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Sensor> _sensors = [];
  bool _isLoading = false;

  List<Sensor> get sensors => _sensors;
  bool get isLoading => _isLoading;
  int get count => _sensors.length;
  int get activeCount => _sensors.where((s) => s.isActive).length;

  Future<void> loadSensors() async {
    _isLoading = true;
    notifyListeners();
    _sensors = await _db.getAllSensors();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createSensor(Sensor sensor) async {
    final id = await _db.insertSensor(sensor);
    if (id > 0) {
      await loadSensors();
      return true;
    }
    return false;
  }

  Future<bool> updateSensor(Sensor sensor) async {
    final result = await _db.updateSensor(sensor);
    if (result > 0) {
      await loadSensors();
      return true;
    }
    return false;
  }

  Future<bool> deleteSensor(int id) async {
    final result = await _db.deleteSensor(id);
    if (result > 0) {
      _sensors.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    }
    return false;
  }

  Sensor? getSensorById(int id) {
    try {
      return _sensors.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }
}
