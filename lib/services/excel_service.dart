import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import '../models/reading.dart';
import '../models/alert.dart';
import '../models/sensor.dart';
import '../utils/helpers.dart';

class ExcelService {
  Future<File> generateReadingsExcel(
      List<Reading> readings, List<Sensor> sensors) async {
    final excel = Excel.createExcel();
    final sheet = excel['Lecturas'];
    _setHeaders(sheet, [
      'ID',
      'Fecha',
      'Hora',
      'Sensor',
      'Temperatura (°C)',
      'Humedad Amb. (%)',
      'Humedad Suelo (%)',
      'Presión (hPa)',
      'Nivel de Riesgo',
    ]);

    final sensorsMap = {for (final s in sensors) s.id: s};
    for (var i = 0; i < readings.length; i++) {
      final r = readings[i];
      final sensor = sensorsMap[r.sensorId];
      sheet
        ..cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: i + 1))
            .value = r.id ?? 0
        ..cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: i + 1))
            .value = Helpers.formatDate(r.timestamp)
        ..cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: i + 1))
            .value = Helpers.formatTime(r.timestamp)
        ..cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: i + 1))
            .value = TextCellValue(sensor?.name ?? 'N/A')
        ..cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: i + 1))
            .value = r.temperature
        ..cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: i + 1))
            .value = r.ambientHumidity
        ..cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: i + 1))
            .value = r.soilHumidity
        ..cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: i + 1))
            .value = r.atmosphericPressure
        ..cell(CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: i + 1))
            .value = TextCellValue(Helpers.getRiskLevelText(r.riskLevel));
    }

    return _saveFile(excel, 'reporte_lecturas_${DateTime.now().millisecondsSinceEpoch}.xlsx');
  }

  Future<File> generateAlertsExcel(List<FrostAlert> alerts) async {
    final excel = Excel.createExcel();
    final sheet = excel['Alertas'];
    _setHeaders(sheet, [
      'ID',
      'Fecha',
      'Sensor',
      'Nivel',
      'Temperatura',
      'Humedad',
      'Mensaje',
      'Reconocida',
    ]);

    for (var i = 0; i < alerts.length; i++) {
      final a = alerts[i];
      sheet
        ..cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: i + 1))
            .value = a.id ?? 0
        ..cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: i + 1))
            .value = Helpers.formatDateTime(a.createdAt)
        ..cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: i + 1))
            .value = TextCellValue(a.sensorName)
        ..cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: i + 1))
            .value = TextCellValue(Helpers.getRiskLevelText(a.riskLevel))
        ..cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: i + 1))
            .value = a.temperature
        ..cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: i + 1))
            .value = a.humidity
        ..cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: i + 1))
            .value = TextCellValue(a.message)
        ..cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: i + 1))
            .value = TextCellValue(a.acknowledged ? 'Sí' : 'No');
    }

    return _saveFile(excel, 'reporte_alertas_${DateTime.now().millisecondsSinceEpoch}.xlsx');
  }

  Future<File> generateSensorsExcel(List<Sensor> sensors) async {
    final excel = Excel.createExcel();
    final sheet = excel['Sensores'];
    _setHeaders(sheet, [
      'ID',
      'Código',
      'Nombre',
      'Tipo',
      'Modelo',
      'Conexión',
      'MAC',
      'IP',
      'Latitud',
      'Longitud',
      'Ubicación',
      'Estado',
    ]);

    for (var i = 0; i < sensors.length; i++) {
      final s = sensors[i];
      sheet
        ..cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: i + 1))
            .value = s.id ?? 0
        ..cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: i + 1))
            .value = TextCellValue(s.code)
        ..cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: i + 1))
            .value = TextCellValue(s.name)
        ..cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: i + 1))
            .value = TextCellValue(s.type)
        ..cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: i + 1))
            .value = TextCellValue(s.model)
        ..cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: i + 1))
            .value = TextCellValue(s.connectionType)
        ..cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: i + 1))
            .value = TextCellValue(s.macAddress ?? '')
        ..cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: i + 1))
            .value = TextCellValue(s.ipAddress ?? '')
        ..cell(CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: i + 1))
            .value = s.latitude ?? 0
        ..cell(CellIndex.indexByColumnRow(columnIndex: 9, rowIndex: i + 1))
            .value = s.longitude ?? 0
        ..cell(CellIndex.indexByColumnRow(columnIndex: 10, rowIndex: i + 1))
            .value = TextCellValue(s.location)
        ..cell(CellIndex.indexByColumnRow(columnIndex: 11, rowIndex: i + 1))
            .value = TextCellValue(s.isActive ? 'Activo' : 'Inactivo');
    }
    return _saveFile(excel, 'reporte_sensores_${DateTime.now().millisecondsSinceEpoch}.xlsx');
  }

  void _setHeaders(Sheet sheet, List<String> headers) {
    for (var i = 0; i < headers.length; i++) {
      final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.fromHexString('2E7D32'),
        fontColorHex: ExcelColor.fromHexString('FFFFFF'),
      );
    }
  }

  Future<File> _saveFile(Excel excel, String name) async {
    final bytes = excel.encode();
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes!);
    return file;
  }

  Future<void> open(File file) async {
    await OpenFilex.open(file.path);
  }
}
