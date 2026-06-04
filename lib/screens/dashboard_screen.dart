import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/sensor_provider.dart';
import '../providers/reading_provider.dart';
import '../providers/alert_provider.dart';
import '../widgets/metric_card.dart';
import '../widgets/risk_badge.dart';
import '../utils/constants.dart';
import 'history_screen.dart';
import 'map_screen.dart';
import 'reports_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sensorProv = context.watch<SensorProvider>();
    final readingProv = context.watch<ReadingProvider>();
    final alertProv = context.watch<AlertProvider>();

    final latest = readingProv.latestReading;
    return Scaffold(
      appBar: AppBar(
        title: const Text('FROST ALERT'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              sensorProv.loadSensors();
              readingProv.loadReadings();
              alertProv.loadAlerts();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await sensorProv.loadSensors();
          await readingProv.loadReadings();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _greeting(context),
            const SizedBox(height: 16),
            if (latest != null) _riskBanner(context, latest.riskLevel),
            const SizedBox(height: 16),
            _quickStats(context, sensorProv.count, alertProv.count, sensorProv.activeCount),
            const SizedBox(height: 16),
            _metricsGrid(context, latest),
            const SizedBox(height: 16),
            _shortcutsGrid(context),
            const SizedBox(height: 16),
            _chartCard(context, readingProv),
            const SizedBox(height: 16),
            _alertsPreview(context, alertProv),
          ],
        ),
      ),
    );
  }

  Widget _greeting(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bienvenido,',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text(
              'Panel de Control',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold, color: AppColors.primaryDark),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            DateFormat('EEEE d', 'es_ES').format(DateTime.now()),
            style: const TextStyle(
                color: AppColors.primary, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _riskBanner(BuildContext context, int riskLevel) {
    Color color;
    String title;
    String message;
    IconData icon;
    switch (riskLevel) {
      case AppConstants.alertHigh:
        color = AppColors.danger;
        title = '¡ALERTA DE HELADA!';
        message = 'Riesgo ALTO detectado. Tome acciones inmediatas.';
        icon = Icons.warning_amber_rounded;
        break;
      case AppConstants.alertModerate:
        color = AppColors.warning;
        title = 'Precaución';
        message = 'Riesgo MODERADO de helada. Manténgase atento.';
        icon = Icons.error_outline;
        break;
      default:
        color = AppColors.success;
        title = 'Condiciones Normales';
        message = 'Sin riesgo de helada en este momento.';
        icon = Icons.check_circle_outline;
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(message,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.95), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickStats(
      BuildContext context, int sensors, int alerts, int active) {
    return Row(
      children: [
        Expanded(
          child: MetricCard(
            title: 'Sensores',
            value: '$sensors',
            unit: 'totales',
            icon: Icons.sensors,
            color: AppColors.primary,
            subtitle: '$active activos',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MetricCard(
            title: 'Alertas',
            value: '$alerts',
            unit: 'registradas',
            icon: Icons.warning_amber_rounded,
            color: AppColors.danger,
          ),
        ),
      ],
    );
  }

  Widget _metricsGrid(BuildContext context, latest) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        MetricCard(
          title: 'Temperatura',
          value: latest != null ? latest.temperature.toStringAsFixed(1) : '--',
          unit: '°C',
          icon: Icons.thermostat,
          color: AppColors.danger,
        ),
        MetricCard(
          title: 'Humedad Amb.',
          value: latest != null ? latest.ambientHumidity.toStringAsFixed(0) : '--',
          unit: '%',
          icon: Icons.water_drop,
          color: AppColors.info,
        ),
        MetricCard(
          title: 'Humedad Suelo',
          value: latest != null ? latest.soilHumidity.toStringAsFixed(0) : '--',
          unit: '%',
          icon: Icons.grass,
          color: Colors.brown,
        ),
        MetricCard(
          title: 'Presión',
          value: latest != null ? latest.atmosphericPressure.toStringAsFixed(0) : '--',
          unit: 'hPa',
          icon: Icons.speed,
          color: AppColors.primary,
        ),
      ],
    );
  }

  Widget _shortcutsGrid(BuildContext context) {
    final items = [
      ('Historial', Icons.history, AppColors.info, () {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const HistoryScreen()));
      }),
      ('Mapa', Icons.map, AppColors.success, () {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const MapScreen()));
      }),
      ('Reportes', Icons.picture_as_pdf, AppColors.warning, () {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ReportsScreen()));
      }),
      ('Exportar', Icons.share, AppColors.primary, () {}),
    ];
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: items
          .map((i) => InkWell(
                onTap: i.$4,
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: i.$3.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(i.$2, color: i.$3, size: 26),
                    ),
                    const SizedBox(height: 6),
                    Text(i.$1,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w500)),
                  ],
                ),
              ))
          .toList(),
    );
  }

  Widget _chartCard(BuildContext context, ReadingProvider readingProv) {
    final readings = readingProv.readings.take(10).toList().reversed.toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tendencia de Temperatura',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: readings.isEmpty
                  ? const Center(child: Text('Sin datos disponibles'))
                  : LineChart(LineChartData(
                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                      titlesData: const FlTitlesData(
                        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
                        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: List.generate(readings.length,
                              (i) => FlSpot(i.toDouble(), readings[i].temperature)),
                          isCurved: true,
                          color: AppColors.danger,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.danger.withOpacity(0.15)),
                        ),
                      ],
                    )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _alertsPreview(BuildContext context, AlertProvider alertProv) {
    final recent = alertProv.alerts.take(3).toList();
    if (recent.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(Icons.shield_outlined,
                  color: AppColors.success, size: 40),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Sin alertas recientes. Sus cultivos están seguros.',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text('Alertas Recientes',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ),
        ...recent.map((a) => Card(
              child: ListTile(
                leading: Icon(
                  a.riskLevel == AppConstants.alertHigh
                      ? Icons.warning_amber_rounded
                      : Icons.error_outline,
                  color: a.riskLevel == AppConstants.alertHigh
                      ? AppColors.danger
                      : AppColors.warning,
                  size: 30,
                ),
                title: Text(a.sensorName,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(a.message,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: RiskBadge(riskLevel: a.riskLevel),
              ),
            )),
      ],
    );
  }
}
