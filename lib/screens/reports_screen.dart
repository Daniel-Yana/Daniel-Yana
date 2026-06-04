import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/reading_provider.dart';
import '../providers/alert_provider.dart';
import '../providers/sensor_provider.dart';
import '../services/pdf_service.dart';
import '../services/excel_service.dart';
import '../utils/constants.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  Future<void> _generate(BuildContext context, String type) async {
    final sensorProv = context.read<SensorProvider>();
    final readingProv = context.read<ReadingProvider>();
    final alertProv = context.read<AlertProvider>();

    if (sensorProv.sensors.isEmpty && readingProv.readings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No hay datos para generar el reporte'),
      ));
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      if (type == 'pdf_readings') {
        final file = await PdfService()
            .generateReadingsReport(readingProv.readings, sensorProv.sensors);
        Navigator.pop(context);
        await Share.shareXFiles([XFile(file.path)],
            text: 'Reporte de Lecturas - FROST ALERT');
      } else if (type == 'pdf_alerts') {
        final file = await PdfService().generateAlertsReport(alertProv.alerts);
        Navigator.pop(context);
        await Share.shareXFiles([XFile(file.path)],
            text: 'Reporte de Alertas - FROST ALERT');
      } else if (type == 'pdf_sensors') {
        final file =
            await PdfService().generateSensorsReport(sensorProv.sensors);
        Navigator.pop(context);
        await Share.shareXFiles([XFile(file.path)],
            text: 'Reporte de Sensores - FROST ALERT');
      } else if (type == 'excel_readings') {
        final file = await ExcelService()
            .generateReadingsExcel(readingProv.readings, sensorProv.sensors);
        Navigator.pop(context);
        await Share.shareXFiles([XFile(file.path)],
            text: 'Reporte de Lecturas - FROST ALERT');
      } else if (type == 'excel_alerts') {
        final file =
            await ExcelService().generateAlertsExcel(alertProv.alerts);
        Navigator.pop(context);
        await Share.shareXFiles([XFile(file.path)],
            text: 'Reporte de Alertas - FROST ALERT');
      } else if (type == 'excel_sensors') {
        final file =
            await ExcelService().generateSensorsExcel(sensorProv.sensors);
        Navigator.pop(context);
        await Share.shareXFiles([XFile(file.path)],
            text: 'Reporte de Sensores - FROST ALERT');
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error al generar: $e'),
        backgroundColor: AppColors.danger,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Generación de Reportes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Reportes PDF',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _reportCard(
            context,
            'Reporte de Lecturas',
            'Histórico de lecturas de sensores con análisis de riesgo',
            Icons.picture_as_pdf,
            AppColors.danger,
            () => _generate(context, 'pdf_readings'),
          ),
          _reportCard(
            context,
            'Reporte de Alertas',
            'Listado completo de alertas generadas por el sistema',
            Icons.picture_as_pdf,
            AppColors.warning,
            () => _generate(context, 'pdf_alerts'),
          ),
          _reportCard(
            context,
            'Reporte de Sensores',
            'Inventario y configuración de sensores registrados',
            Icons.picture_as_pdf,
            AppColors.info,
            () => _generate(context, 'pdf_sensors'),
          ),
          const SizedBox(height: 24),
          const Text('Reportes Excel',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _reportCard(
            context,
            'Lecturas (Excel)',
            'Hoja de cálculo con todas las lecturas',
            Icons.table_chart,
            AppColors.success,
            () => _generate(context, 'excel_readings'),
          ),
          _reportCard(
            context,
            'Alertas (Excel)',
            'Hoja de cálculo con todas las alertas',
            Icons.table_chart,
            AppColors.success,
            () => _generate(context, 'excel_alerts'),
          ),
          _reportCard(
            context,
            'Sensores (Excel)',
            'Hoja de cálculo con sensores',
            Icons.table_chart,
            AppColors.success,
            () => _generate(context, 'excel_sensors'),
          ),
        ],
      ),
    );
  }

  Widget _reportCard(BuildContext context, String title, String desc,
      IconData icon, Color color, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(desc, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.download, color: AppColors.primary),
        onTap: onTap,
      ),
    );
  }
}
