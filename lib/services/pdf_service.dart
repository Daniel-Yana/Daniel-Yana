import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import '../models/reading.dart';
import '../models/alert.dart';
import '../models/sensor.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class PdfService {
  Future<File> generateReadingsReport(
      List<Reading> readings, List<Sensor> sensors) async {
    final pdf = pw.Document();
    final sensorsMap = {for (final s in sensors) s.id: s};

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (ctx) => _buildHeader('Reporte de Lecturas'),
        footer: (ctx) => _buildFooter(ctx),
        build: (ctx) => [
          _buildSummary(readings, sensors),
          pw.SizedBox(height: 20),
          _buildReadingsTable(readings, sensorsMap),
        ],
      ),
    );

    return _saveFile(pdf, 'reporte_lecturas_${DateTime.now().millisecondsSinceEpoch}.pdf');
  }

  Future<File> generateAlertsReport(List<FrostAlert> alerts) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (ctx) => _buildHeader('Reporte de Alertas'),
        footer: (ctx) => _buildFooter(ctx),
        build: (ctx) => [
          _buildAlertsSummary(alerts),
          pw.SizedBox(height: 20),
          _buildAlertsTable(alerts),
        ],
      ),
    );
    return _saveFile(pdf, 'reporte_alertas_${DateTime.now().millisecondsSinceEpoch}.pdf');
  }

  Future<File> generateSensorsReport(List<Sensor> sensors) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (ctx) => _buildHeader('Reporte de Sensores'),
        footer: (ctx) => _buildFooter(ctx),
        build: (ctx) => [
          pw.Text('Sensores Registrados: ${sensors.length}',
              style: pw.TextStyle(
                  fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 20),
          _buildSensorsTable(sensors),
        ],
      ),
    );
    return _saveFile(pdf, 'reporte_sensores_${DateTime.now().millisecondsSinceEpoch}.pdf');
  }

  pw.Widget _buildHeader(String title) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 16),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
            bottom: pw.BorderSide(color: PdfColor.fromInt(0xFF2E7D32), width: 2)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('FROST ALERT',
                  style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromInt(0xFF1B5E20))),
              pw.Text(title,
                  style: const pw.TextStyle(
                      fontSize: 14, color: PdfColors.grey700)),
            ],
          ),
          pw.Text(Helpers.formatDateTime(DateTime.now()),
              style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(pw.Context ctx) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 12),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(AppConstants.appName,
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey)),
          pw.Text('Página ${ctx.pageNumber} de ${ctx.pagesCount}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey)),
        ],
      ),
    );
  }

  pw.Widget _buildSummary(List<Reading> readings, List<Sensor> sensors) {
    final highRisk = readings.where((r) => r.riskLevel == 3).length;
    final moderate = readings.where((r) => r.riskLevel == 2).length;
    final noRisk = readings.where((r) => r.riskLevel == 1).length;
    final avgTemp = readings.isEmpty
        ? 0.0
        : readings.map((r) => r.temperature).reduce((a, b) => a + b) /
            readings.length;

    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromInt(0xFFE8F5E9),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Resumen General',
              style: pw.TextStyle(
                  fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          _summaryRow('Total de lecturas:', '${readings.length}'),
          _summaryRow('Sensores activos:', '${sensors.length}'),
          _summaryRow('Riesgo Alto:', '$highRisk'),
          _summaryRow('Riesgo Moderado:', '$moderate'),
          _summaryRow('Sin Riesgo:', '$noRisk'),
          _summaryRow('Temp. Promedio:', '${avgTemp.toStringAsFixed(1)}°C'),
        ],
      ),
    );
  }

  pw.Widget _summaryRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label),
          pw.Text(value, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  pw.Widget _buildReadingsTable(
      List<Reading> readings, Map<int?, Sensor> sensors) {
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(
          color: PdfColors.white, fontWeight: pw.FontWeight.bold),
      headerDecoration:
          pw.BoxDecoration(color: PdfColor.fromInt(0xFF2E7D32)),
      cellAlignment: pw.Alignment.centerLeft,
      cellPadding: const pw.EdgeInsets.all(6),
      headers: ['Fecha', 'Sensor', 'Temp°C', 'Hum.Amb%', 'Hum.Sue%', 'Presión', 'Riesgo'],
      data: readings.map((r) {
        final sensor = sensors[r.sensorId];
        return [
          Helpers.formatDateTime(r.timestamp),
          sensor?.name ?? 'N/A',
          r.temperature.toStringAsFixed(1),
          r.ambientHumidity.toStringAsFixed(1),
          r.soilHumidity.toStringAsFixed(1),
          r.atmosphericPressure.toStringAsFixed(1),
          Helpers.getRiskLevelText(r.riskLevel),
        ];
      }).toList(),
    );
  }

  pw.Widget _buildAlertsTable(List<FrostAlert> alerts) {
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(
          color: PdfColors.white, fontWeight: pw.FontWeight.bold),
      headerDecoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFFD32F2F)),
      cellPadding: const pw.EdgeInsets.all(6),
      headers: ['Fecha', 'Sensor', 'Nivel', 'Temp°C', 'Hum%', 'Mensaje'],
      data: alerts.map((a) {
        return [
          Helpers.formatDateTime(a.createdAt),
          a.sensorName,
          Helpers.getRiskLevelText(a.riskLevel),
          a.temperature.toStringAsFixed(1),
          a.humidity.toStringAsFixed(1),
          a.message,
        ];
      }).toList(),
    );
  }

  pw.Widget _buildAlertsSummary(List<FrostAlert> alerts) {
    final high = alerts.where((a) => a.riskLevel == 3).length;
    final mod = alerts.where((a) => a.riskLevel == 2).length;
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromInt(0xFFFFEBEE),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Resumen de Alertas',
              style: pw.TextStyle(
                  fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          _summaryRow('Total alertas:', '${alerts.length}'),
          _summaryRow('Riesgo Alto:', '$high'),
          _summaryRow('Riesgo Moderado:', '$mod'),
        ],
      ),
    );
  }

  pw.Widget _buildSensorsTable(List<Sensor> sensors) {
    return pw.TableHelper.fromTextArray(
      headerStyle: pw.TextStyle(
          color: PdfColors.white, fontWeight: pw.FontWeight.bold),
      headerDecoration:
          pw.BoxDecoration(color: PdfColor.fromInt(0xFF2E7D32)),
      cellPadding: const pw.EdgeInsets.all(6),
      headers: ['Código', 'Nombre', 'Tipo', 'Modelo', 'Conexión', 'Ubicación', 'Estado'],
      data: sensors.map((s) {
        return [
          s.code,
          s.name,
          s.type,
          s.model,
          s.connectionType.toUpperCase(),
          s.location,
          s.isActive ? 'Activo' : 'Inactivo',
        ];
      }).toList(),
    );
  }

  Future<File> _saveFile(pw.Document pdf, String name) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  Future<void> open(File file) async {
    await OpenFilex.open(file.path);
  }
}
