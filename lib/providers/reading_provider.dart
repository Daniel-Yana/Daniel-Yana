import 'package:flutter/foundation.dart';
import '../models/reading.dart';
import '../database/database_helper.dart';

class ReadingProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Reading> _readings = [];
  Reading? _latestReading;
  bool _isLoading = false;

  List<Reading> get readings => _readings;
  Reading? get latestReading => _latestReading;
  bool get isLoading => _isLoading;
  int get count => _readings.length;

  Future<void> loadReadings({int? sensorId, int? limit}) async {
    _isLoading = true;
    notifyListeners();
    _readings = await _db.getAllReadings(sensorId: sensorId, limit: limit);
    if (_readings.isNotEmpty) {
      _latestReading = _readings.first;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addReading(Reading reading) async {
    await _db.insertReading(reading);
    _readings.insert(0, reading);
    _latestReading = reading;
    notifyListeners();
  }

  Future<void> refresh() async {
    await loadReadings();
  }
}
