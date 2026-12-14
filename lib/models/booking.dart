class Booking {
  const Booking({
    required this.guestName,
    required this.phoneNumber,
    required this.checkIn,
    required this.guests,
    required this.roomPreference,
    required this.pricePerNight,
    required this.breakfastIncluded,
  });

  final String guestName;
  final String phoneNumber;
  final DateTime checkIn;
  final int guests;
  final String roomPreference;
  final int pricePerNight;
  final bool breakfastIncluded;

  Map<String, Object> toMap() => {
    'guestName': guestName,
    'phoneNumber': phoneNumber,
    'checkIn': checkIn,
    'guests': guests,
    'roomPreference': roomPreference,
    'pricePerNight': pricePerNight,
    'breakfastIncluded': breakfastIncluded,
    'status': 'confirmed',
  };
}
