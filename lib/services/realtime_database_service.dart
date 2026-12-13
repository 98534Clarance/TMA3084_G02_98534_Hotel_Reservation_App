import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:hotel_reservation_app/models/service_item.dart';
import 'package:hotel_reservation_app/services/service_repository.dart';

class RealtimeDatabaseService implements ServiceRepository {
  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
        'https://tma3084-hotel-reservation-default-rtdb.asia-southeast1.firebasedatabase.app/',
  );

  DatabaseReference _servicesFor(String uid) =>
      _database.ref('services').child(uid);

  @override
  Stream<List<ServiceItem>> watchServices(String uid) {
    return _servicesFor(uid).onValue.map((event) {
      final value = event.snapshot.value;
      if (value == null) return <ServiceItem>[];
      if (value is! Map) {
        throw const FormatException('Services data must be a JSON object.');
      }

      return value.entries.map((entry) {
        return ServiceItem.fromMap(
          id: entry.key.toString(),
          data: Map<String, dynamic>.from(entry.value as Map),
        );
      }).toList();
    });
  }

  @override
  Future<void> createService(String uid, ServiceItem service) async {
    await _servicesFor(uid).push().set(service.toMap());
  }

  @override
  Future<void> updateService(String uid, ServiceItem service) async {
    await _servicesFor(uid).child(service.id).update(service.toMap());
  }

  @override
  Future<void> deleteService(String uid, String serviceId) async {
    await _servicesFor(uid).child(serviceId).remove();
  }
}
