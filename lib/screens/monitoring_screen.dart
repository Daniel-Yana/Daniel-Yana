import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/sensor.dart';
import '../models/reading.dart';
import '../providers/sensor_provider.dart';
import '../providers/reading_provider.dart';
import '../providers/alert_provider.dart';
import '../providers/settings_provider.dart';
import '../services/wifi_service.dart';
import '../services/bluetooth_service.dart';
import '../services/simulation_service.dart';
import '../widgets/risk_badge.dart';
import '../widgets/empty_state.dart';
import '../utils/constants.dart';

class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  final WifiService _wifiService = WifiService();
  final BluetoothService _btService = BluetoothService();
  final SimulationService _simService = SimulationService();
  StreamSubscription? _readingSub;
  Sensor? _selectedSensor;
  Reading? _currentReading;
  String _statusMessage = 'Selecciona un sensor para iniciar';
  bool _isMonitoring = false;
  String _mode = 'simulated';

  @override
  void dispose() {
    _readingSub?.cancel();
    _wifiService.dispose();
    _btService.dispose();
    _simService.dispose();
    super.dispose();
  }

  void _startSimulation(Sensor sensor) {
    _stopAll();
    setState(() {
      _selectedSensor = sensor;
      _mode = 'simulated';
      _isMonitoring = true;
      _statusMessage = 'Simulando datos de ${sensor.name}';
    });
    _readingSub = _simService.startSimulation(sensor).listen((reading) {
      _onNewReading(sensor, reading);
    });
  }

  void _startWifi(Sensor sensor) async {
    _stopAll();
    final settings = context.read<SettingsProvider>();
    setState(() {
      _selectedSensor = sensor;
      _mode = 'wifi';
      _isMonitoring = true;
      _statusMessage = 'Conectando vía WiFi...';
    });
    _readingSub =
        _wifiService.startMonitoring(sensor, settings.apiUrl).listen((r) {
      _onNewReading(sensor, r);
    }, onError: (e) {
      setState(() => _statusMessage = 'Error WiFi: $e');
    });
  }

  void _startBluetooth(Sensor sensor) async {
    _stopAll();
    setState(() {
      _selectedSensor = sensor;
      _mode = 'bluetooth';
      _isMonitoring = true;
      _statusMessage = 'Conectando vía Bluetooth...';
    });
    final ok = await _btService.connectToSensor(sensor);
    if (ok) {
      _readingSub = _btService.readingStream.listen((r) {
        _onNewReading(sensor, r);
      });
    } else {
      setState(() {
        _isMonitoring = false;
        _statusMessage = 'No se pudo conectar Bluetooth';
      });
    }
  }

  void _onNewReading(Sensor sensor, Reading reading) async {
    setState(() {
      _currentReading = reading;
      _statusMessage =
          'Última actualización: ${DateFormat('HH:mm:ss').format(reading.timestamp)}';
    });
    await context.read<ReadingProvider>().addReading(reading);
    if (!mounted) return;
    await context.read<AlertProvider>().processReadingForAlerts(reading, sensor);
  }

  void _stopAll() {
    _readingSub?.cancel();
    _readingSub = null;
    _wifiService.stopMonitoring();
    _simService.stop();
    _btService.disconnect();
    setState(() {
      _isMonitoring = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sensors = context.watch<SensorProvider>().sensors;
    return Scaffold(
      appBar: AppBar(title: const Text('Monitoreo en Tiempo Real')),
      body: Column(
        children: [
          if (sensors.isEmpty)
            const Expanded(
              child: EmptyState(
                icon: Icons.sensors_off,
                title: 'Sin sensores',
                message: 'Registra sensores para iniciar el monitoreo',
              ),
            )
          else ...[
            _sensorSelector(sensors),
            _modeSelector(),
            _liveCard(),
            _statusFooter(),
          ],
        ],
      ),
    );
  }

  Widget _sensorSelector(List<Sensor> sensors) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: DropdownButtonFormField<Sensor>(
        value: _selectedSensor,
        decoration: const InputDecoration(
          labelText: 'Sensor activo',
          prefixIcon: Icon(Icons.sensors),
        ),
        items: sensors
            .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
            .toList(),
        onChanged: (s) {
          if (s != null) {
            setState(() => _selectedSensor = s);
            _stopAll();
          }
        },
      ),
    );
  }

  Widget _modeSelector() {
    final sensor = _selectedSensor;
    if (sensor == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _startSimulation(sensor),
              icon: const Icon(Icons.science_outlined, size: 18),
              label: const Text('Simular'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _mode == 'simulated'
                    ? AppColors.primary
                    : AppColors.grayLight,
                foregroundColor: _mode == 'simulated'
                    ? Colors.white
                    : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: sensor.connectionType == 'wifi'
                  ? () => _startWifi(sensor)
                  : null,
              icon: const Icon(Icons.wifi, size: 18),
              label: const Text('WiFi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _mode == 'wifi'
                    ? AppColors.primary
                    : AppColors.grayLight,
                foregroundColor: _mode == 'wifi'
                    ? Colors.white
                    : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: sensor.connectionType == 'bluetooth'
                  ? () => _startBluetooth(sensor)
                  : null,
              icon: const Icon(Icons.bluetooth, size: 18),
              label: const Text('BT'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _mode == 'bluetooth'
                    ? AppColors.primary
                    : AppColors.grayLight,
                foregroundColor: _mode == 'bluetooth'
                    ? Colors.white
                    : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(
              _isMonitoring ? Icons.stop_circle : Icons.play_circle,
              size: 36,
              color: _isMonitoring ? AppColors.danger : AppColors.success,
            ),
            onPressed: _isMonitoring ? _stopAll : null,
            tooltip: 'Detener',
          ),
        ],
      ),
    );
  }

  Widget _liveCard() {
    if (_currentReading == null) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.monitor_heart,
                  size: 80, color: AppColors.primaryLight),
              const SizedBox(height: 16),
              const Text('Inicia el monitoreo para ver lecturas',
                  style: TextStyle(fontSize: 15)),
            ],
          ),
        ),
      );
    }
    final r = _currentReading!;
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_selectedSensor?.name ?? '',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        RiskBadge(riskLevel: r.riskLevel, fontSize: 13),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _liveMetric(
                              'Temperatura',
                              '${r.temperature.toStringAsFixed(1)}°C',
                              Icons.thermostat,
                              AppColors.danger),
                        ),
                        Expanded(
                          child: _liveMetric(
                              'Humedad',
                              '${r.ambientHumidity.toStringAsFixed(0)}%',
                              Icons.water_drop,
                              AppColors.info),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _liveMetric(
                              'H. Suelo',
                              '${r.soilHumidity.toStringAsFixed(0)}%',
                              Icons.grass,
                              Colors.brown),
                        ),
                        Expanded(
                          child: _liveMetric(
                              'Presión',
                              '${r.atmosphericPressure.toStringAsFixed(0)}',
                              Icons.speed,
                              AppColors.primary,
                              'hPa'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _liveMetric(String title, String value, IconData icon, Color color,
      [String unit = '']) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 6),
          Text(title,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
          if (unit.isNotEmpty)
            Text(unit,
                style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _statusFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: _isMonitoring
          ? AppColors.success.withOpacity(0.1)
          : AppColors.grayLight,
      child: Row(
        children: [
          Icon(
            _isMonitoring ? Icons.fiber_manual_record : Icons.info_outline,
            color: _isMonitoring ? AppColors.danger : AppColors.textSecondary,
            size: 14,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _statusMessage,
              style: const TextStyle(fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
