import 'package:geolocator/geolocator.dart';

enum LocationStatus { ok, serviceOff, denied, deniedForever }

class LocationResult {
  const LocationResult(this.status, [this.latitude, this.longitude]);

  final LocationStatus status;
  final double? latitude;
  final double? longitude;
}

abstract class LocationService {
  Future<LocationResult> current();
}

class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationResult> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationResult(LocationStatus.serviceOff);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult(LocationStatus.deniedForever);
    }
    if (permission == LocationPermission.denied) {
      return const LocationResult(LocationStatus.denied);
    }
    final p = await Geolocator.getCurrentPosition();
    return LocationResult(LocationStatus.ok, p.latitude, p.longitude);
  }
}
