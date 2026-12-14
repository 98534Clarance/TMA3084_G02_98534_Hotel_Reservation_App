import 'package:hotel_reservation_app/models/booking.dart';
import 'package:material_ui/material_ui.dart';

class BookingConfirmationPage extends StatelessWidget {
  const BookingConfirmationPage({
    super.key,
    required this.booking,
    required this.bookingId,
  });

  final Booking booking;
  final String bookingId;

  String get _roomName => switch (booking.roomPreference) {
    'single' => 'Single room',
    'double' => 'Double room',
    'family' => 'Family room',
    _ => booking.roomPreference,
  };

  @override
  Widget build(BuildContext context) {
    final checkIn = MaterialLocalizations.of(
      context,
    ).formatShortDate(booking.checkIn);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Confirmed'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 72,
                  color: Colors.green,
                ),
                const SizedBox(height: 16),
                Text(
                  'Your booking is confirmed',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Column(
                    children: [
                      _detail('Guest', booking.guestName),
                      _detail('Check-in', checkIn),
                      _detail('Guests', booking.guests.toString()),
                      _detail('Room type', _roomName),
                      _detail('Price', 'RM ${booking.pricePerNight} / night'),
                      _detail(
                        'Breakfast',
                        booking.breakfastIncluded ? 'Included' : 'Not included',
                      ),
                      _detail('Booking reference', bookingId),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detail(String label, String value) {
    return ListTile(title: Text(label), subtitle: Text(value));
  }
}
