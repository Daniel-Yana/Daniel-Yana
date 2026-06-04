import 'package:intl/intl.dart';
import '../utils/constants.dart';

class Helpers {
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm:ss').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm:ss').format(date);
  }

  static String getRiskLevelText(int level) {
    switch (level) {
      case AppConstants.alertHigh:
        return 'RIESGO ALTO';
      case AppConstants.alertModerate:
        return 'RIESGO MODERADO';
      default:
        return 'SIN RIESGO';
    }
  }

  static int calculateFrostRisk(double temperature, double humidity) {
    if (temperature <= AppConstants.frostHighTemp &&
        humidity >= AppConstants.frostHighHumidity) {
      return AppConstants.alertHigh;
    } else if (temperature > AppConstants.frostHighTemp &&
        temperature <= AppConstants.frostModerateTemp) {
      return AppConstants.alertModerate;
    } else {
      return AppConstants.alertNone;
    }
  }

  static String validateEmail(String email) {
    if (email.isEmpty) return 'El correo es obligatorio';
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(email)) return 'Correo inválido';
    return '';
  }

  static String validatePassword(String password) {
    if (password.isEmpty) return 'La contraseña es obligatoria';
    if (password.length < 4) return 'Mínimo 4 caracteres';
    return '';
  }
}
