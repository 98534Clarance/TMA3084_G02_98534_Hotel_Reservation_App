import 'package:material_ui/material_ui.dart';

enum RoomPreference { single, double, family }

class RoomType {
  RoomType({
    required this.preference,
    required this.name,
    required this.icon,
    required this.description,
    required this.pricePerNight,
    this.isExpanded = false,
  });

  final RoomPreference preference;
  final String name;
  final IconData icon;
  final String description;
  final int pricePerNight;
  bool isExpanded;
}

List<RoomType> buildRooms(RoomPreference preferred) {
  return [
    RoomType(
      preference: RoomPreference.single,
      name: 'Single Room',
      icon: Icons.person,
      description: 'One guest, single bed.',
      pricePerNight: 120,
      isExpanded: preferred == RoomPreference.single,
    ),
    RoomType(
      preference: RoomPreference.double,
      name: 'Double Room',
      icon: Icons.bed,
      description: 'Two guests, one double bed.',
      pricePerNight: 180,
      isExpanded: preferred == RoomPreference.double,
    ),
    RoomType(
      preference: RoomPreference.family,
      name: 'Family Room',
      icon: Icons.family_restroom,
      description: 'Four guests, two beds, living area.',
      pricePerNight: 260,
      isExpanded: preferred == RoomPreference.family,
    ),
  ];
}
