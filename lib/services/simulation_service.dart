import 'dart:async';
import 'dart:math';
import '../models/reading.dart';
import '../models/sensor.dart';
import '../utils/helpers.dart';

class SimulationService {
  Timer? _timer;
  final _readingController = StreamController<Reading>.broadcast();
  Sensor? _currentSensor;
  bool _isRunning = false;

  bool get isRunning => _isRunning;

  Stream<Reading> startSimulation(Sensor sensor) {
    _readingController = StreamController<Reading>.broadcast();
    _currentSensor = sensor;
    _isRunning = true;

    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      _generateReading();
    });
    _generateReading();
    return _readingController.stream;
  }

  void _generateReading() {
    if (_currentSensor == null) return;
    final random = Random();
    final temp = 1.0 + random.nextDouble() * 8.0;
    final ambHum = 50.0 + random.nextDouble() * 40.0;
    final soilHum = 30.0 + random.nextDouble() * 50.0;
    final pressure = 1008.0 + random.nextDouble() * 10.0;
    final risk = Helpers.calculateFrostRisk(temp, ambHum);

    _readingController.add(Reading(
      sensorId: _currentSensor!.id ?? 0,
      temperature: double.parse(temp.toStringAsFixed(1)),
      ambientHumidity: double.parse(ambHum.toStringAsFixed(1)),
      soilHumidity: double.parse(soilHum.toStringAsFixed(1)),
      atmosphericPressure: double.parse(pressure.toStringAsFixed(1)),
      riskLevel: risk,
    ));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _readingController.close();
    _isRunning = false;
  }

  void dispose() {
    stop();
  }
}
