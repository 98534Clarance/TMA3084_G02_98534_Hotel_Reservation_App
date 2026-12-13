import 'package:hotel_reservation_app/models/service_item.dart';

abstract interface class ServiceRepository {
  Stream<List<ServiceItem>> watchServices(String uid);

  Future<void> createService(String uid, ServiceItem service);

  Future<void> updateService(String uid, ServiceItem service);

  Future<void> deleteService(String uid, String serviceId);
}
