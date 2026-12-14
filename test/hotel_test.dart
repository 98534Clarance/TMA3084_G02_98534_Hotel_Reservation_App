import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/hotel.dart';

void main() {
  test('parses hotel coordinates stored as Firestore numbers', () {
    final hotel = Hotel.fromMap(
      id: 'hotel-1',
      data: {'name': 'StayEasy Hotel', 'latitude': 1, 'longitude': 110.5},
    );

    expect(hotel.id, 'hotel-1');
    expect(hotel.name, 'StayEasy Hotel');
    expect(hotel.latitude, 1);
    expect(hotel.longitude, 110.5);
  });

  test('rejects invalid hotel coordinates', () {
    expect(
      () => Hotel.fromMap(
        id: 'hotel-1',
        data: {'name': 'StayEasy Hotel', 'latitude': 91, 'longitude': 110.5},
      ),
      throwsFormatException,
    );
  });

  test('finds the closest hotel and handles an empty list', () {
    const hotels = [
      Hotel(id: 'far', name: 'Far Hotel', latitude: 0, longitude: 0.05),
      Hotel(id: 'near', name: 'Near Hotel', latitude: 0, longitude: 0.001),
    ];

    expect(
      findNearestHotel(hotels: hotels, latitude: 0, longitude: 0)?.id,
      'near',
    );
    expect(
      findNearestHotel(hotels: const [], latitude: 0, longitude: 0),
      isNull,
    );
  });
}
