import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';
import '../widgets/empty_state.dart';
import '../utils/constants.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  LatLng _center = const LatLng(-13.5170, -71.9786);

  @override
  Widget build(BuildContext context) {
    final sensors = context.watch<SensorProvider>().sensors;
    final withLocation = sensors.where((s) => s.latitude != null && s.longitude != null).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de Sensores'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              if (withLocation.isNotEmpty) {
                _mapController.move(
                    LatLng(withLocation.first.latitude!, withLocation.first.longitude!),
                    14);
              }
            },
          ),
        ],
      ),
      body: withLocation.isEmpty
          ? EmptyState(
              icon: Icons.location_off,
              title: 'Sin ubicaciones',
              message: 'Registra coordenadas en tus sensores para verlos aquí',
            )
          : FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _center,
                initialZoom: 12,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.frostalert.app',
                ),
                MarkerLayer(
                  markers: withLocation
                      .map((s) => Marker(
                            point: LatLng(s.latitude!, s.longitude!),
                            width: 50,
                            height: 70,
                            child: GestureDetector(
                              onTap: () => _showSensorInfo(s.name, s.location, s.model),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 4)
                                      ],
                                    ),
                                    child: const Icon(Icons.location_on,
                                        color: AppColors.primary, size: 36),
                                  ),
                                ],
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
      bottomSheet: withLocation.isNotEmpty
          ? Container(
              color: Theme.of(context).cardColor,
              padding: const EdgeInsets.all(12),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _legendItem(Colors.green, 'Sensores activos'),
                    _legendItem(Colors.grey, 'Inactivos'),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Icon(Icons.location_on, color: color, size: 18),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  void _showSensorInfo(String name, String location, String model) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.place, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(child: Text(location)),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.memory, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text('Modelo: $model'),
            ]),
          ],
        ),
      ),
    );
  }
}
