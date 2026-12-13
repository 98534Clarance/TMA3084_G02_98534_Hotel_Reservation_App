import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<UserCredential> register(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> login(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> deleteCurrentAccount(String password) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No user is currently signed in.');
    }

    final email = user.email;
    final supportsPasswordReauthentication = user.providerData.any(
      (provider) => provider.providerId == 'password',
    );
    if (email == null || !supportsPasswordReauthentication) {
      throw UnsupportedError(
        'Account deletion is currently supported for email/password accounts.',
      );
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
    await user.delete();
  }

  User? get currentUser => _auth.currentUser;
}
