import 'dart:math' as math;

class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.address,
    required this.price,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String address;
  final num price;
  final double latitude;
  final double longitude;

  /// Returns null when latitude or longitude is missing or not a number.
  static Hotel? fromMap(String id, Map<String, dynamic> d) {
    final lat = d['latitude'];
    final lng = d['longitude'];
    if (lat is! num || lng is! num) return null;
    final price = d['price'];
    return Hotel(
      id: id,
      name: (d['name'] as String?) ?? '',
      address: (d['address'] as String?) ?? '',
      price: price is num ? price : 0,
      latitude: lat.toDouble(),
      longitude: lng.toDouble(),
    );
  }
}

/// Straight-line distance between two points, in kilometres (haversine).
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const earthKm = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earthKm * math.asin(math.sqrt(a));
}

/// The hotel closest to the given point, or null for an empty list.
Hotel? nearestHotel(double lat, double lng, List<Hotel> hotels) {
  Hotel? best;
  var bestKm = double.infinity;
  for (final h in hotels) {
    final km = distanceKm(lat, lng, h.latitude, h.longitude);
    if (km < bestKm) {
      bestKm = km;
      best = h;
    }
  }
  return best;
}
