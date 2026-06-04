import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/reading.dart';
import '../models/sensor.dart';
import '../utils/helpers.dart';

class WifiService {
  StreamController<Reading>? _readingController;
  Timer? _pollingTimer;
  String? _currentEndpoint;
  Sensor? _currentSensor;
  bool _isMonitoring = false;

  bool get isMonitoring => _isMonitoring;

  Stream<Reading> startMonitoring(Sensor sensor, String apiUrl) {
    _readingController = StreamController<Reading>.broadcast();
    _currentSensor = sensor;
    _isMonitoring = true;
    _currentEndpoint = '$apiUrl/sensor/${sensor.code}/data';

    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      await _fetchData();
    });
    _fetchData();
    return _readingController!.stream;
  }

  Future<void> _fetchData() async {
    if (_currentEndpoint == null || _currentSensor == null) return;
    try {
      final response = await http
          .get(Uri.parse(_currentEndpoint!))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final reading = Reading.fromJson(json);
        final risk = Helpers.calculateFrostRisk(
            reading.temperature, reading.ambientHumidity);
        _readingController?.add(Reading(
          sensorId: _currentSensor!.id ?? 0,
          temperature: reading.temperature,
          ambientHumidity: reading.ambientHumidity,
          soilHumidity: reading.soilHumidity,
          atmosphericPressure: reading.atmosphericPressure,
          riskLevel: risk,
        ));
      }
    } catch (_) {
      // Silenciar errores de red: el endpoint puede no estar disponible
    }
  }

  Future<bool> testConnection(String apiUrl) async {
    try {
      final response = await http
          .get(Uri.parse('$apiUrl/health'))
          .timeout(const Duration(seconds: 3));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> sendData(String apiUrl, Map<String, dynamic> data) async {
    try {
      final response = await http
          .post(
            Uri.parse('$apiUrl/reading'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 3));
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  void stopMonitoring() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _readingController?.close();
    _readingController = null;
    _isMonitoring = false;
  }

  void dispose() {
    stopMonitoring();
  }
}
