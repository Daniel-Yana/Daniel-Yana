import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sensor.dart';
import '../providers/sensor_provider.dart';
import '../services/location_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_indicator.dart';
import '../utils/constants.dart';

class SensorsScreen extends StatelessWidget {
  const SensorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<SensorProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Sensores')),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator())
          : prov.sensors.isEmpty
              ? EmptyState(
                  icon: Icons.sensors_off,
                  title: 'No hay sensores registrados',
                  message: 'Agrega tu primer sensor para comenzar',
                  action: ElevatedButton.icon(
                    onPressed: () => _openForm(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar Sensor'),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: prov.loadSensors,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: prov.sensors.length,
                    itemBuilder: (_, i) =>
                        _sensorCard(context, prov.sensors[i]),
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
    );
  }

  Widget _sensorCard(BuildContext context, Sensor sensor) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: sensor.isActive
              ? AppColors.primary.withOpacity(0.15)
              : Colors.grey.withOpacity(0.2),
          child: Icon(
            sensor.connectionType == 'bluetooth'
                ? Icons.bluetooth
                : Icons.wifi,
            color: sensor.isActive
                ? AppColors.primary
                : Colors.grey,
          ),
        ),
        title: Text(sensor.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${sensor.code} • ${sensor.model}',
                style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Row(
              children: [
                StatusIndicator(
                    isActive: sensor.isActive,
                    label: sensor.isActive ? 'Activo' : 'Inactivo'),
                const SizedBox(width: 10),
                Icon(Icons.place,
                    size: 12, color: AppColors.textSecondary),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(sensor.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit') {
              _openForm(context, sensor: sensor);
            } else if (v == 'delete') {
              _confirmDelete(context, sensor);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Editar')),
            PopupMenuItem(value: 'delete', child: Text('Eliminar')),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Sensor sensor) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar Sensor'),
        content: Text('¿Eliminar "${sensor.name}"? Se perderán sus lecturas.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              Navigator.pop(context);
              final ok = await context
                  .read<SensorProvider>()
                  .deleteSensor(sensor.id!);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(ok
                      ? 'Sensor eliminado'
                      : 'No se pudo eliminar'),
                  backgroundColor: ok ? AppColors.success : AppColors.danger,
                ));
              }
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _openForm(BuildContext context, {Sensor? sensor}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SensorFormScreen(sensor: sensor)),
    );
  }
}

class SensorFormScreen extends StatefulWidget {
  final Sensor? sensor;
  const SensorFormScreen({super.key, this.sensor});

  @override
  State<SensorFormScreen> createState() => _SensorFormScreenState();
}

class _SensorFormScreenState extends State<SensorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _model = TextEditingController();
  final _mac = TextEditingController();
  final _ip = TextEditingController();
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  final _location = TextEditingController();
  String _type = 'Temperatura';
  String _connection = 'wifi';
  bool _active = true;
  final _locationService = LocationService();

  @override
  void initState() {
    super.initState();
    if (widget.sensor != null) {
      final s = widget.sensor!;
      _code.text = s.code;
      _name.text = s.name;
      _model.text = s.model;
      _mac.text = s.macAddress ?? '';
      _ip.text = s.ipAddress ?? '';
      _lat.text = s.latitude?.toString() ?? '';
      _lng.text = s.longitude?.toString() ?? '';
      _location.text = s.location;
      _type = s.type;
      _connection = s.connectionType;
      _active = s.isActive;
    }
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _model.dispose();
    _mac.dispose();
    _ip.dispose();
    _lat.dispose();
    _lng.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    final pos = await _locationService.getCurrentPosition();
    if (pos != null && mounted) {
      setState(() {
        _lat.text = pos.latitude.toString();
        _lng.text = pos.longitude.toString();
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final s = Sensor(
      id: widget.sensor?.id,
      code: _code.text.trim(),
      name: _name.text.trim(),
      type: _type,
      model: _model.text.trim(),
      connectionType: _connection,
      macAddress: _mac.text.trim().isEmpty ? null : _mac.text.trim(),
      ipAddress: _ip.text.trim().isEmpty ? null : _ip.text.trim(),
      latitude: double.tryParse(_lat.text),
      longitude: double.tryParse(_lng.text),
      location: _location.text.trim(),
      isActive: _active,
    );
    final prov = context.read<SensorProvider>();
    final ok = widget.sensor == null
        ? await prov.createSensor(s)
        : await prov.updateSensor(s);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.sensor == null
            ? 'Sensor creado correctamente'
            : 'Sensor actualizado'),
        backgroundColor: AppColors.success,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sensor == null ? 'Nuevo Sensor' : 'Editar Sensor'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _code,
              decoration: const InputDecoration(
                labelText: 'Código',
                prefixIcon: Icon(Icons.qr_code),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                prefixIcon: Icon(Icons.label_outline),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(
                labelText: 'Tipo de sensor',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 'Temperatura', child: Text('Temperatura')),
                DropdownMenuItem(value: 'Humedad', child: Text('Humedad')),
                DropdownMenuItem(value: 'Multisensor', child: Text('Multisensor')),
                DropdownMenuItem(value: 'Presión', child: Text('Presión Atmosférica')),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _model,
              decoration: const InputDecoration(
                labelText: 'Modelo (DHT22, DS18B20, BMP280, etc.)',
                prefixIcon: Icon(Icons.memory),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _connection,
              decoration: const InputDecoration(
                labelText: 'Tipo de conexión',
                prefixIcon: Icon(Icons.settings_input_antenna),
              ),
              items: const [
                DropdownMenuItem(value: 'wifi', child: Text('WiFi (ESP32)')),
                DropdownMenuItem(value: 'bluetooth', child: Text('Bluetooth (HC-05/06)')),
                DropdownMenuItem(value: 'api', child: Text('API REST')),
              ],
              onChanged: (v) => setState(() => _connection = v!),
            ),
            const SizedBox(height: 12),
            if (_connection == 'bluetooth')
              TextFormField(
                controller: _mac,
                decoration: const InputDecoration(
                  labelText: 'Dirección MAC',
                  prefixIcon: Icon(Icons.bluetooth),
                ),
              ),
            if (_connection == 'wifi' || _connection == 'api')
              TextFormField(
                controller: _ip,
                decoration: const InputDecoration(
                  labelText: 'Dirección IP',
                  prefixIcon: Icon(Icons.wifi),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _lat,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Latitud',
                      prefixIcon: Icon(Icons.my_location),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _lng,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Longitud',
                      prefixIcon: Icon(Icons.my_location),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.gps_fixed, color: AppColors.primary),
                  onPressed: _getCurrentLocation,
                  tooltip: 'Obtener GPS',
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(
                labelText: 'Ubicación / Referencia',
                prefixIcon: Icon(Icons.place_outlined),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              value: _active,
              onChanged: (v) => setState(() => _active = v),
              title: const Text('Sensor activo'),
              activeColor: AppColors.primary,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(widget.sensor == null ? 'Guardar' : 'Actualizar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
