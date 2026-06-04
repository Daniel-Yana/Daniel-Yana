import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/reading_provider.dart';
import '../providers/sensor_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/risk_badge.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  int? _filterSensor;
  int _displayLimit = 50;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sensors = context.watch<SensorProvider>().sensors;
    final readings = context.watch<ReadingProvider>().readings;
    final filtered = _filterSensor == null
        ? readings
        : readings.where((r) => r.sensorId == _filterSensor).toList();
    final displayed = filtered.take(_displayLimit).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Lecturas'),
        bottom: TabBar(
          controller: _tab,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'Lista'),
            Tab(icon: Icon(Icons.bar_chart), text: 'Gráficos'),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    value: _filterSensor,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por sensor',
                      prefixIcon: Icon(Icons.filter_list),
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Todos')),
                      ...sensors.map((s) => DropdownMenuItem(
                          value: s.id, child: Text(s.name)))
                    ],
                    onChanged: (v) => setState(() => _filterSensor = v),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                displayed.isEmpty
                    ? const EmptyState(
                        icon: Icons.inbox,
                        title: 'No hay lecturas',
                        message: 'Las lecturas aparecerán aquí')
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: displayed.length,
                        itemBuilder: (_, i) => _readingCard(displayed[i], sensors),
                      ),
                displayed.isEmpty
                    ? const EmptyState(
                        icon: Icons.show_chart,
                        title: 'Sin datos',
                        message: 'No hay lecturas para graficar')
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            _tempChart(displayed),
                            const SizedBox(height: 16),
                            _humidityChart(displayed),
                          ],
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _readingCard(reading, sensors) {
    final sensor = sensors.firstWhere(
      (s) => s.id == reading.sensorId,
      orElse: () => sensors.first,
    );
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.15),
          child: const Icon(Icons.thermostat, color: AppColors.primary),
        ),
        title: Text('${sensor.name} • ${reading.temperature.toStringAsFixed(1)}°C',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${Helpers.formatDateTime(reading.timestamp)}\n'
          'H.Amb: ${reading.ambientHumidity.toStringAsFixed(0)}%  '
          'H.Sue: ${reading.soilHumidity.toStringAsFixed(0)}%  '
          'P: ${reading.atmosphericPressure.toStringAsFixed(0)}hPa',
          style: const TextStyle(fontSize: 12),
        ),
        isThreeLine: true,
        trailing: RiskBadge(riskLevel: reading.riskLevel),
      ),
    );
  }

  Widget _tempChart(List readings) {
    final data = readings.reversed.toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Temperatura (°C)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: LineChart(LineChartData(
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                titlesData: const FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false))),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(data.length,
                        (i) => FlSpot(i.toDouble(), data[i].temperature)),
                    isCurved: true,
                    color: AppColors.danger,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _humidityChart(List readings) {
    final data = readings.reversed.toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Humedad Ambiental (%)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: LineChart(LineChartData(
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                titlesData: const FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false))),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(data.length,
                        (i) => FlSpot(i.toDouble(), data[i].ambientHumidity)),
                    isCurved: true,
                    color: AppColors.info,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              )),
            ),
          ],
        ),
      ),
    );
  }
}
