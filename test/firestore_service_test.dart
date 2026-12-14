import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/service_item.dart';
import 'package:hotel_reservation_app/services/firestore_service.dart';

void main() {
  test('watches hotel names and coordinates from Firestore', () async {
    final firestore = FakeFirebaseFirestore();
    final service = FirestoreService(firestore: firestore);
    await firestore.collection('hotels').doc('stay-easy').set({
      'name': 'StayEasy Hotel',
      'latitude': 1.46829,
      'longitude': 110.42905,
    });

    final hotels = await service.watchHotels().first;

    expect(hotels, hasLength(1));
    expect(hotels.single.id, 'stay-easy');
    expect(hotels.single.name, 'StayEasy Hotel');
    expect(hotels.single.latitude, 1.46829);
    expect(hotels.single.longitude, 110.42905);
  });

  test('streams and performs user-scoped Firestore service CRUD', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreService(firestore: firestore);
    const userId = 'user-123';
    const service = ServiceItem(
      id: '',
      title: 'Laundry',
      description: 'Self-service laundry room',
      iconName: 'Laundry',
    );
    final snapshots = StreamIterator<List<ServiceItem>>(
      repository.watchServices(userId),
    );
    addTearDown(snapshots.cancel);

    expect(await snapshots.moveNext(), isTrue);
    expect(snapshots.current, isEmpty);
    await repository.createService(userId, service);
    expect(await snapshots.moveNext(), isTrue);
    final created = snapshots.current.single;

    expect(created.id, isNotEmpty);
    expect(created.title, service.title);
    expect(created.description, service.description);
    expect(created.iconName, service.iconName);
    expect(await repository.watchServices('other-user').first, isEmpty);

    final updated = ServiceItem(
      id: created.id,
      title: 'Laundry room',
      description: 'Updated description',
      iconName: 'Other',
    );
    await repository.updateService(userId, updated);
    expect(await snapshots.moveNext(), isTrue);
    final saved = snapshots.current.single;

    expect(saved.id, created.id);
    expect(saved.title, updated.title);
    expect(saved.description, updated.description);
    expect(saved.iconName, updated.iconName);

    await repository.deleteService(userId, created.id);
    expect(await snapshots.moveNext(), isTrue);
    expect(snapshots.current, isEmpty);
  });
}
