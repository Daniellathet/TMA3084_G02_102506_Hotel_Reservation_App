import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hotel_reservation_app/location_service.dart';

class _FakeGeolocator extends GeolocatorPlatform {
  _FakeGeolocator({
    this.enabled = true,
    this.checked = LocationPermission.whileInUse,
    this.requested = LocationPermission.whileInUse,
  });

  final bool enabled;
  final LocationPermission checked;
  final LocationPermission requested;

  @override
  Future<bool> isLocationServiceEnabled() async => enabled;

  @override
  Future<LocationPermission> checkPermission() async => checked;

  @override
  Future<LocationPermission> requestPermission() async => requested;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    return Position(
      longitude: 110.425,
      latitude: 1.464,
      timestamp: DateTime(2026),
      accuracy: 1,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

void main() {
  final service = GeolocatorLocationService();

  test('returns serviceOff when location service is disabled', () async {
    GeolocatorPlatform.instance = _FakeGeolocator(enabled: false);
    final res = await service.current();
    expect(res.status, LocationStatus.serviceOff);
  });

  test('returns deniedForever when permission is permanently denied', () async {
    GeolocatorPlatform.instance = _FakeGeolocator(
      checked: LocationPermission.deniedForever,
    );
    final res = await service.current();
    expect(res.status, LocationStatus.deniedForever);
  });

  test('returns denied when requestPermission stays denied', () async {
    GeolocatorPlatform.instance = _FakeGeolocator(
      checked: LocationPermission.denied,
      requested: LocationPermission.denied,
    );
    final res = await service.current();
    expect(res.status, LocationStatus.denied);
  });

  test('returns ok with coordinates when granted', () async {
    GeolocatorPlatform.instance = _FakeGeolocator(
      checked: LocationPermission.whileInUse,
    );
    final res = await service.current();
    expect(res.status, LocationStatus.ok);
    expect(res.latitude, 1.464);
    expect(res.longitude, 110.425);
  });
}
