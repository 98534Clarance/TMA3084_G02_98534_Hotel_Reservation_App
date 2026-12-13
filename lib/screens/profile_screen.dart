import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hotel_reservation_app/screens/login_screen.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  bool _isUpdatingName = false;
  bool _isDeletingAccount = false;

  Future<void> _updateDisplayName() async {
    final controller = TextEditingController(
      text: FirebaseAuth.instance.currentUser?.displayName ?? '',
    );
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update display name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Display name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (!mounted || newName == null) return;
    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Display name cannot be empty.')),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No user is currently signed in.')),
      );
      return;
    }

    setState(() => _isUpdatingName = true);
    try {
      await user.updateDisplayName(newName);
      await user.reload();
      if (!mounted) return;

      setState(() {});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Display name updated.')));
    } on FirebaseAuthException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update display name.')),
      );
    } finally {
      if (mounted) setState(() => _isUpdatingName = false);
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not available';
    return date.toLocal().toString().split('.').first;
  }

  String _formatProviders(List<UserInfo> providers) {
    if (providers.isEmpty) return 'No linked providers';

    return providers
        .map((provider) {
          final details = <String>[
            'Provider: ${provider.providerId}',
            'Provider user ID: ${provider.uid}',
            if (provider.email != null) 'Email: ${provider.email}',
            if (provider.displayName != null)
              'Display name: ${provider.displayName}',
            if (provider.phoneNumber != null) 'Phone: ${provider.phoneNumber}',
          ];
          return details.join('\n');
        })
        .join('\n\n');
  }

  Future<String?> _requestAccountDeletion() async {
    final controller = TextEditingController();
    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: const Text('Delete account?'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'This permanently deletes your Firebase Authentication '
                  'account. Realtime Database records are not deleted '
                  'automatically.',
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  autofocus: true,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Current password',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setDialogState(() {}),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                ),
                onPressed: controller.text.isEmpty
                    ? null
                    : () => Navigator.pop(dialogContext, controller.text),
                child: const Text('Delete account'),
              ),
            ],
          ),
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> _deleteAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('No user is currently signed in.');
      return;
    }
    if (user.email == null ||
        !user.providerData.any(
          (provider) => provider.providerId == 'password',
        )) {
      _showMessage(
        'Account deletion currently supports email/password accounts only.',
      );
      return;
    }

    final password = await _requestAccountDeletion();
    if (!mounted || password == null) return;

    setState(() => _isDeletingAccount = true);
    try {
      await _authService.deleteCurrentAccount(password);
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      _showMessage(_deletionErrorMessage(error));
    } on StateError catch (error) {
      if (!mounted) return;
      _showMessage(error.message.toString());
    } on UnsupportedError catch (error) {
      if (!mounted) return;
      _showMessage(error.message.toString());
    } finally {
      if (mounted) setState(() => _isDeletingAccount = false);
    }
  }

  String _deletionErrorMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'wrong-password' ||
      'invalid-credential' => 'The password is incorrect. Please try again.',
      'requires-recent-login' =>
        'Please sign in again before deleting your account.',
      'network-request-failed' =>
        'Network error. Check your connection and try again.',
      'too-many-requests' =>
        'Too many attempts. Please wait before trying again.',
      _ => 'Could not delete account: ${error.message ?? error.code}',
    };
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const Center(child: Text('No user is currently signed in.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _profileDetail('Email', user.email ?? 'Not available'),
                _profileDetail('Display name', user.displayName ?? 'Not set'),
                _profileDetail('User ID', user.uid),
                _profileDetail(
                  'Account created',
                  _formatDate(user.metadata.creationTime),
                ),
                _profileDetail(
                  'Last sign in',
                  _formatDate(user.metadata.lastSignInTime),
                ),
                _profileDetail(
                  'Sign-in providers',
                  _formatProviders(user.providerData),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _isUpdatingName || _isDeletingAccount
                      ? null
                      : _updateDisplayName,
                  icon: const Icon(Icons.edit),
                  label: Text(
                    _isUpdatingName ? 'Updating...' : 'Update display name',
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                  onPressed: _isUpdatingName || _isDeletingAccount
                      ? null
                      : _deleteAccount,
                  icon: const Icon(Icons.delete_forever),
                  label: Text(
                    _isDeletingAccount
                        ? 'Deleting account...'
                        : 'Delete account',
                  ),
                ),
              ],
            ),
    );
  }

  Widget _profileDetail(String label, String value) {
    return Card(
      child: ListTile(title: Text(label), subtitle: SelectableText(value)),
    );
  }
}
