import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hotel_reservation_app/models/service_item.dart';
import 'package:hotel_reservation_app/services/service_repository.dart';

class FirestoreService implements ServiceRepository {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore =
          firestore ?? FirebaseFirestore.instanceFor(app: Firebase.app());

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _servicesFor(String uid) =>
      _firestore.collection('users').doc(uid).collection('services');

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
