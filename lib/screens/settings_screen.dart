import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _apiCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _apiCtrl.text = context.read<SettingsProvider>().apiUrl;
  }

  @override
  void dispose() {
    _apiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (auth.currentUser != null) _userCard(auth),
          const _SectionTitle('Apariencia'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Modo oscuro'),
            value: settings.isDarkMode,
            activeColor: AppColors.primary,
            onChanged: settings.setDarkMode,
          ),
          const _SectionTitle('Notificaciones'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active),
            title: const Text('Notificaciones activas'),
            value: settings.notificationsEnabled,
            activeColor: AppColors.primary,
            onChanged: settings.setNotifications,
          ),
          const _SectionTitle('Conectividad'),
          SwitchListTile(
            secondary: const Icon(Icons.bluetooth),
            title: const Text('Bluetooth (HC-05/HC-06)'),
            value: settings.bluetoothEnabled,
            activeColor: AppColors.primary,
            onChanged: settings.setBluetooth,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.wifi),
            title: const Text('WiFi (ESP32)'),
            value: settings.wifiEnabled,
            activeColor: AppColors.primary,
            onChanged: settings.setWifi,
          ),
          ListTile(
            leading: const Icon(Icons.cloud_outlined),
            title: const Text('URL del API REST'),
            subtitle: Text(_apiCtrl.text,
                style: const TextStyle(fontSize: 12)),
            trailing: TextButton(
              onPressed: () => _editApiUrl(settings),
              child: const Text('Editar'),
            ),
          ),
          const _SectionTitle('Actualización'),
          ListTile(
            leading: const Icon(Icons.timer),
            title: const Text('Frecuencia de actualización'),
            subtitle: Text('Cada ${settings.updateFrequency} segundos'),
            trailing: DropdownButton<int>(
              value: settings.updateFrequency,
              underline: const SizedBox(),
              items: const [5, 10, 30, 60, 120, 300]
                  .map((s) =>
                      DropdownMenuItem(value: s, child: Text('${s}s')))
                  .toList(),
              onChanged: (v) {
                if (v != null) settings.setUpdateFrequency(v);
              },
            ),
          ),
          const _SectionTitle('Información'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Versión'),
            trailing: Text('1.0.0'),
          ),
          const ListTile(
            leading: Icon(Icons.developer_mode),
            title: Text('Desarrollado con Flutter & IA Ready'),
            subtitle: Text('Preparado para predicciones inteligentes'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.danger),
            title: const Text('Cerrar sesión',
                style: TextStyle(color: AppColors.danger)),
            onTap: () async {
              await auth.logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _userCard(AuthProvider auth) {
    final u = auth.currentUser!;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: Text(
              u.fullName.isNotEmpty ? u.fullName[0].toUpperCase() : 'U',
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(u.fullName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                Text(u.email,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12)),
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    u.role.toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _editApiUrl(SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('URL del API REST'),
        content: TextField(
          controller: _apiCtrl,
          decoration: const InputDecoration(
            labelText: 'http://192.168.1.100:8080/api',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              settings.setApiUrl(_apiCtrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
            color: AppColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1),
      ),
    );
  }
}
