import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Saves bookings. The form depends on this interface, so tests can run
/// without Firebase.
abstract class BookingRepository {
  Future<void> save({
    required String guestName,
    required String phone,
    required DateTime checkIn,
    required int guests,
    required String roomType,
    required bool breakfast,
  });
}

class FirestoreBookingRepository implements BookingRepository {
  @override
  Future<void> save({
    required String guestName,
    required String phone,
    required DateTime checkIn,
    required int guests,
    required String roomType,
    required bool breakfast,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    await FirebaseFirestore.instance.collection('reservations').add({
      'userId': user?.uid,
      'userEmail': user?.email,
      'guestName': guestName,
      'phone': phone,
      'checkIn': Timestamp.fromDate(checkIn),
      'guests': guests,
      'roomType': roomType,
      'breakfast': breakfast,
      'created_at': FieldValue.serverTimestamp(),
    });
  }
}
