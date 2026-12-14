import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel.dart';
import 'package:hotel_reservation_app/hotel_repository.dart';
import 'package:hotel_reservation_app/location_service.dart';
import 'package:hotel_reservation_app/map_page.dart';

class _FakeHotelRepository implements HotelRepository {
  _FakeHotelRepository(this.hotels);

  final List<Hotel> hotels;

  @override
  Stream<List<Hotel>> watch() => Stream.value(hotels);
}

class _FakeLocationService implements LocationService {
  @override
  Future<LocationResult> current() async =>
      const LocationResult(LocationStatus.denied);
}

void main() {
  const hotel = Hotel(
    id: 'test-hotel',
    name: 'FCSIT Hotel',
    address: 'Kota Samarahan',
    price: 250,
    latitude: 1.46829,
    longitude: 110.42905,
  );

  testWidgets('marker opens details and selecting confirms the hotel', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MapPage(
          hotels: _FakeHotelRepository([hotel]),
          location: _FakeLocationService(),
          showTiles: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('hotelMarker-test-hotel')));
    await tester.pumpAndSettle();

    expect(find.text('FCSIT Hotel'), findsOneWidget);
    expect(find.text('RM 250 per night'), findsOneWidget);
    expect(find.text('Distance from FCSIT: 0 m'), findsOneWidget);
    expect(find.text('Select Hotel'), findsOneWidget);

    await tester.tap(find.byKey(const Key('selectHotelButton')));
    await tester.pumpAndSettle();

    expect(find.text('Select Hotel'), findsNothing);
    expect(find.text('FCSIT Hotel selected.'), findsOneWidget);
  });
}
