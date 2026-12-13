import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/service_item.dart';

void main() {
  test('service item stores fields in the Realtime Database format', () {
    const item = ServiceItem(
      id: 'service-1',
      title: 'Laundry',
      description: 'Self-service laundry room',
      iconName: 'Laundry',
    );

    final stored = item.toMap();
    final restored = ServiceItem.fromMap(id: item.id, data: stored);

    expect(stored, {
      'title': 'Laundry',
      'description': 'Self-service laundry room',
      'iconName': 'Laundry',
    });
    expect(restored.id, item.id);
    expect(restored.title, item.title);
    expect(restored.description, item.description);
    expect(restored.iconName, item.iconName);
  });
}
