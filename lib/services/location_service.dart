import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  Future<bool> requestPermission() async {
    final permission = await Permission.locationWhenInUse.request();
    return permission.isGranted;
  }

  Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await requestPermission();
      if (!hasPermission) return null;
      final isEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isEnabled) return null;
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }

  Future<double?> getLatitude() async {
    final pos = await getCurrentPosition();
    return pos?.latitude;
  }

  Future<double?> getLongitude() async {
    final pos = await getCurrentPosition();
    return pos?.longitude;
  }
}
