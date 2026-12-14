import 'package:material_ui/material_ui.dart';
import 'package:hotel_reservation_app/screens/login_screen.dart';
import 'package:hotel_reservation_app/screens/map_screen.dart';
import 'package:hotel_reservation_app/screens/register_screen.dart';
import 'package:hotel_reservation_app/models/hotel.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.hotelsStream});

  final Stream<List<Hotel>>? hotelsStream;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.hotel, size: 72, color: Colors.indigo),
                  const SizedBox(height: 20),
                  Text(
                    'Welcome to StayEasy',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sign in or create an account to plan your stay.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    key: const ValueKey('welcome-register'),
                    onPressed: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const RegisterScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('New User Account'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const ValueKey('welcome-login'),
                    onPressed: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const LoginScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.login),
                    label: const Text('Login'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const ValueKey('welcome-map'),
                    onPressed: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => MapScreen(hotelsStream: hotelsStream),
                      ),
                    ),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Hotel Map'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
