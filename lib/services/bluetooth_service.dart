import 'dart:async';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/reading.dart';
import '../models/sensor.dart';
import '../utils/helpers.dart';

class BluetoothService {
  StreamSubscription? _dataSubscription;
  final _readingController = StreamController<Reading>.broadcast();
  final _statusController = StreamController<String>.broadcast();

  Stream<Reading> get readingStream => _readingController.stream;
  Stream<String> get statusStream => _statusController.stream;

  bool _isConnected = false;
  bool get isConnected => _isConnected;

  Future<bool> requestPermissions() async {
    final permissions = await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();

    return permissions.values.every((status) => status.isGranted);
  }

  Future<List<ScanResult>> scanDevices({Duration timeout = const Duration(seconds: 8)}) async {
    final granted = await requestPermissions();
    if (!granted) return [];

    _statusController.add('Escaneando dispositivos Bluetooth...');

    final results = <ScanResult>[];
    FlutterBluePlus.startScan(timeout: timeout);

    final subscription = FlutterBluePlus.scanResults.listen((r) {
      for (final result in r) {
        if (!results.any((e) => e.device.remoteId == result.device.remoteId)) {
          results.add(result);
        }
      }
    });

    await Future.delayed(timeout);
    await subscription.cancel();
    await FlutterBluePlus.stopScan();
    _statusController.add('Escaneo finalizado: ${results.length} dispositivos');
    return results;
  }

  Future<bool> connectToSensor(Sensor sensor) async {
    if (sensor.macAddress == null) return false;
    try {
      _statusController.add('Conectando a ${sensor.name}...');
      final device = BluetoothDevice.fromId(sensor.macAddress!);
      await device.connect(timeout: const Duration(seconds: 10));
      _isConnected = true;
      _statusController.add('Conectado a ${sensor.name}');

      final services = await device.discoverServices();
      for (final service in services) {
        for (final characteristic in service.characteristics) {
          if (characteristic.properties.notify) {
            await characteristic.setNotifyValue(true);
            _dataSubscription =
                characteristic.lastValueStream.listen((value) {
              _parseBluetoothData(value, sensor);
            });
          }
        }
      }
      return true;
    } catch (e) {
      _statusController.add('Error de conexión: $e');
      _isConnected = false;
      return false;
    }
  }

  void _parseBluetoothData(List<int> data, Sensor sensor) {
    try {
      final jsonString = utf8.decode(data);
      final json = jsonDecode(jsonString);
      final reading = Reading.fromJson(json);
      final riskLevel = Helpers.calculateFrostRisk(
          reading.temperature, reading.ambientHumidity);
      _readingController.add(Reading(
        sensorId: sensor.id ?? 0,
        temperature: reading.temperature,
        ambientHumidity: reading.ambientHumidity,
        soilHumidity: reading.soilHumidity,
        atmosphericPressure: reading.atmosphericPressure,
        riskLevel: riskLevel,
      ));
    } catch (e) {
      _statusController.add('Error al parsear datos: $e');
    }
  }

  Future<void> disconnect() async {
    await _dataSubscription?.cancel();
    await FlutterBluePlus.connectedSystemDevices.then((devices) async {
      for (final device in devices) {
        await device.disconnect();
      }
    });
    _isConnected = false;
    _statusController.add('Desconectado');
  }

  void dispose() {
    _dataSubscription?.cancel();
    _readingController.close();
    _statusController.close();
  }
}
