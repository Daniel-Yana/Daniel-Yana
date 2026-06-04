import 'package:flutter/material.dart';
import '../utils/constants.dart';

class StatusIndicator extends StatelessWidget {
  final bool isActive;
  final String? label;

  const StatusIndicator({super.key, required this.isActive, this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: isActive ? AppColors.success : AppColors.grayMedium,
            shape: BoxShape.circle,
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.success.withOpacity(0.4),
                      blurRadius: 6,
                      spreadRadius: 1,
                    )
                  ]
                : null,
          ),
        ),
        if (label != null) ...[
          const SizedBox(width: 6),
          Text(label!,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              )),
        ],
      ],
    );
  }
}
