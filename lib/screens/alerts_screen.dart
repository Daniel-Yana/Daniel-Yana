import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/alert_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/risk_badge.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AlertProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas'),
        actions: [
          if (prov.unreadCount > 0)
            TextButton.icon(
              onPressed: () async {
                for (final a in prov.alerts.where((a) => !a.acknowledged)) {
                  await prov.acknowledgeAlert(a.id!);
                }
              },
              icon: const Icon(Icons.done_all, color: Colors.white),
              label: const Text('Reconocer',
                  style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator())
          : prov.alerts.isEmpty
              ? const EmptyState(
                  icon: Icons.shield,
                  title: 'Sin alertas',
                  message: 'No se han registrado alertas')
              : RefreshIndicator(
                  onRefresh: prov.loadAlerts,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: prov.alerts.length,
                    itemBuilder: (_, i) {
                      final a = prov.alerts[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: a.riskLevel ==
                                    AppConstants.alertHigh
                                ? AppColors.danger.withOpacity(0.2)
                                : AppColors.warning.withOpacity(0.2),
                            child: Icon(
                              a.riskLevel == AppConstants.alertHigh
                                  ? Icons.warning_amber_rounded
                                  : Icons.error_outline,
                              color: a.riskLevel == AppConstants.alertHigh
                                  ? AppColors.danger
                                  : AppColors.warning,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(a.sensorName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                              ),
                              RiskBadge(riskLevel: a.riskLevel),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.message,
                                    style: const TextStyle(fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(
                                  '${Helpers.formatDateTime(a.createdAt)} • '
                                  'T:${a.temperature.toStringAsFixed(1)}°C  '
                                  'H:${a.humidity.toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                if (!a.acknowledged)
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.danger.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text('NO LEÍDA',
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: AppColors.danger,
                                            fontWeight: FontWeight.bold)),
                                  ),
                              ],
                            ),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (v) async {
                              if (v == 'ack') {
                                await prov.acknowledgeAlert(a.id!);
                              } else if (v == 'del') {
                                await prov.deleteAlert(a.id!);
                              }
                            },
                            itemBuilder: (_) => [
                              if (!a.acknowledged)
                                const PopupMenuItem(
                                    value: 'ack', child: Text('Reconocer')),
                              const PopupMenuItem(
                                  value: 'del', child: Text('Eliminar')),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
