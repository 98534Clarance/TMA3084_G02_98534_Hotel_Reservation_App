import 'dart:async';

import 'package:hotel_reservation_app/models/service_item.dart';
import 'package:hotel_reservation_app/services/service_repository.dart';

class FakeServiceRepository implements ServiceRepository {
  FakeServiceRepository({Iterable<ServiceItem> initial = const []})
    : services = initial.toList();

  final List<ServiceItem> services;
  final _updates = StreamController<List<ServiceItem>>.broadcast();
  final List<ServiceItem> created = [];
  final List<ServiceItem> updated = [];
  final List<String> deleted = [];
  String? lastUserId;
  Object? createError;
  Object? updateError;
  Object? deleteError;

  @override
  Stream<List<ServiceItem>> watchServices(String uid) async* {
    lastUserId = uid;
    yield List.unmodifiable(services);
    yield* _updates.stream;
  }

  @override
  Future<void> createService(String uid, ServiceItem service) async {
    lastUserId = uid;
    if (createError != null) throw createError!;
    final saved = ServiceItem(
      id: 'created-${created.length + 1}',
      title: service.title,
      description: service.description,
      iconName: service.iconName,
    );
    created.add(saved);
    services.add(saved);
    _updates.add(List.unmodifiable(services));
  }

  @override
  Future<void> updateService(String uid, ServiceItem service) async {
    lastUserId = uid;
    if (updateError != null) throw updateError!;
    updated.add(service);
    final index = services.indexWhere((item) => item.id == service.id);
    if (index >= 0) services[index] = service;
    _updates.add(List.unmodifiable(services));
  }

  @override
  Future<void> deleteService(String uid, String serviceId) async {
    lastUserId = uid;
    if (deleteError != null) throw deleteError!;
    deleted.add(serviceId);
    services.removeWhere((item) => item.id == serviceId);
    _updates.add(List.unmodifiable(services));
  }

  Future<void> close() => _updates.close();
}
