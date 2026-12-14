import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hotel_reservation_app/models/booking.dart';
import 'package:hotel_reservation_app/models/hotel.dart';
import 'package:hotel_reservation_app/models/service_item.dart';
import 'package:hotel_reservation_app/services/service_repository.dart';

class FirestoreService implements ServiceRepository {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore =
          firestore ?? FirebaseFirestore.instanceFor(app: Firebase.app());

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _servicesFor(String uid) =>
      _firestore.collection('users').doc(uid).collection('services');

  CollectionReference<Map<String, dynamic>> _bookingsFor(String uid) =>
      _firestore.collection('users').doc(uid).collection('bookings');

  Future<String> createBooking(String uid, Booking booking) async {
    final document = await _bookingsFor(
      uid,
    ).add({...booking.toMap(), 'createdAt': FieldValue.serverTimestamp()});
    return document.id;
  }

  Stream<List<Hotel>> watchHotels() {
    return _firestore
        .collection('hotels')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) =>
                    Hotel.fromMap(id: document.id, data: document.data()),
              )
              .toList(),
        );
  }

  @override
  Stream<List<ServiceItem>> watchServices(String uid) {
    return _servicesFor(uid).snapshots().map(
      (snapshot) => snapshot.docs
          .map(
            (document) =>
                ServiceItem.fromMap(id: document.id, data: document.data()),
          )
          .toList(),
    );
  }

  @override
  Future<void> createService(String uid, ServiceItem service) async {
    await _servicesFor(uid).add(service.toMap());
  }

  @override
  Future<void> updateService(String uid, ServiceItem service) async {
    await _servicesFor(uid).doc(service.id).update(service.toMap());
  }

  @override
  Future<void> deleteService(String uid, String serviceId) async {
    await _servicesFor(uid).doc(serviceId).delete();
  }
}
