import 'package:flutter/material.dart';
import '../utils/constants.dart';

class RiskBadge extends StatelessWidget {
  final int riskLevel;
  final double fontSize;
  final EdgeInsets padding;

  const RiskBadge({
    super.key,
    required this.riskLevel,
    this.fontSize = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;
    IconData icon;
    switch (riskLevel) {
      case AppConstants.alertHigh:
        color = AppColors.danger;
        text = 'ALTO';
        icon = Icons.warning_amber_rounded;
        break;
      case AppConstants.alertModerate:
        color = AppColors.warning;
        text = 'MODERADO';
        icon = Icons.error_outline;
        break;
      default:
        color = AppColors.success;
        text = 'SIN RIESGO';
        icon = Icons.check_circle_outline;
    }
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: fontSize + 2),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: fontSize,
            ),
          ),
        ],
      ),
    );
  }
}
