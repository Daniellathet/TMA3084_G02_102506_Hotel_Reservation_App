import 'package:cloud_firestore/cloud_firestore.dart';

import 'hotel.dart';

abstract class HotelRepository {
  Stream<List<Hotel>> watch();
}

class FirestoreHotelRepository implements HotelRepository {
  @override
  Stream<List<Hotel>> watch() {
    return FirebaseFirestore.instance
        .collection('hotels')
        .snapshots()
        .map(
          (s) => s.docs
              .map((d) => Hotel.fromMap(d.id, d.data()))
              .whereType<Hotel>()
              .toList(),
        );
  }
}
