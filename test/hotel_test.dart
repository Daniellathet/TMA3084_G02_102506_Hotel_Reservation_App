import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel.dart';

void main() {
  group('Hotel.fromMap', () {
    test(
      'parses valid numeric fields and defaults missing optional fields',
      () {
        final hotel = Hotel.fromMap('h1', {
          'name': 'Grand Hotel',
          'address': 'Jalan Tun Jugah',
          'price': 250,
          'latitude': 1.5533,
          'longitude': 110.3592,
        });

        expect(hotel, isNotNull);
        expect(hotel!.id, 'h1');
        expect(hotel.name, 'Grand Hotel');
        expect(hotel.address, 'Jalan Tun Jugah');
        expect(hotel.price, 250);
        expect(hotel.latitude, closeTo(1.5533, 1e-6));
        expect(hotel.longitude, closeTo(110.3592, 1e-6));

        final fallback = Hotel.fromMap('h2', {
          'latitude': 1,
          'longitude': 110,
          'price': 'not-a-number',
        });
        expect(fallback, isNotNull);
        expect(fallback!.name, '');
        expect(fallback.address, '');
        expect(fallback.price, 0);
      },
    );

    test(
      'returns null when latitude or longitude is missing or non-numeric',
      () {
        expect(Hotel.fromMap('h1', {'longitude': 110.35}), isNull);
        expect(Hotel.fromMap('h2', {'latitude': 1.55}), isNull);
        expect(
          Hotel.fromMap('h3', {'latitude': '1.55', 'longitude': 110.35}),
          isNull,
        );
      },
    );
  });

  group('distanceKm & nearestHotel', () {
    test(
      'returns 0 for identical coordinates and positive distance otherwise',
      () {
        expect(distanceKm(1.55, 110.35, 1.55, 110.35), 0);
        final d = distanceKm(1.464, 110.425, 1.5533, 110.3592);
        expect(d, greaterThan(5));
        expect(d, lessThan(20));
      },
    );

    test('returns null for empty list and picks closest hotel', () {
      expect(nearestHotel(1.464, 110.425, []), isNull);

      const farHotel = Hotel(
        id: 'far',
        name: 'Far Inn',
        address: 'Far Road',
        price: 180,
        latitude: 1.558,
        longitude: 110.344,
      );
      const nearHotel = Hotel(
        id: 'near',
        name: 'Near Stay',
        address: 'Kota Samarahan',
        price: 150,
        latitude: 1.466,
        longitude: 110.424,
      );

      final closest = nearestHotel(1.464, 110.425, [farHotel, nearHotel]);
      expect(closest?.id, 'near');
    });
  });
}
