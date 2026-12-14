import 'package:geolocator/geolocator.dart';

class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;

  factory Hotel.fromMap({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final name = data['name'];
    final latitude = data['latitude'];
    final longitude = data['longitude'];

    if (name is! String || name.trim().isEmpty) {
      throw const FormatException('Hotel name must be a non-empty string.');
    }
    if (latitude is! num ||
        longitude is! num ||
        !latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw const FormatException('Hotel coordinates are invalid.');
    }

    return Hotel(
      id: id,
      name: name.trim(),
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
    );
  }
}

Hotel? findNearestHotel({
  required List<Hotel> hotels,
  required double latitude,
  required double longitude,
}) {
  if (hotels.isEmpty) return null;

  var nearestHotel = hotels.first;
  var nearestDistance = Geolocator.distanceBetween(
    latitude,
    longitude,
    nearestHotel.latitude,
    nearestHotel.longitude,
  );

  for (final hotel in hotels.skip(1)) {
    final distance = Geolocator.distanceBetween(
      latitude,
      longitude,
      hotel.latitude,
      hotel.longitude,
    );
    if (distance < nearestDistance) {
      nearestHotel = hotel;
      nearestDistance = distance;
    }
  }

  return nearestHotel;
}
