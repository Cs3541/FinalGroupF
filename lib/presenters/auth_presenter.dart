import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/auth_model.dart';

class AuthPresenter {
  final _model = AuthModel();

  Stream<User?> userChanges() => _model.userChanges();

  Future<String?> signUp(String email, String password) =>
      _run(() => _model.signUp(email, password));

  Future<String?> login(String email, String password) =>
      _run(() => _model.login(email, password));

  Future<String?> signInWithGoogle() =>
      _run(_model.signInWithGoogle);

  Future<String?> logout() => _run(_model.logout);

  Future<String?> saveName(String uid, String name) async {
    if (name.trim().isEmpty) return 'Enter your name.';

    return _run(() => _model.saveName(uid, name));
  }

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }

      if (e.code == GoogleSignInExceptionCode.clientConfigurationError) {
        return 'Google sign-in needs to be configured for this app.';
      }

      return 'Google sign-in failed. Please try again.';
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'invalid-email' => 'Enter a valid email address.',
        'email-already-in-use' => 'Email already in use. Try signing in.',
        'weak-password' => 'Choose a stronger password.',
        'user-not-found' || 'wrong-password' || 'invalid-credential' =>
          'Check your sign-in details and try again.',
        'account-exists-with-different-credential' =>
          'Sign in using the method you used to create this account.',
        'operation-not-allowed' => 'This sign-in method is disabled.',
        'popup-closed-by-user' || 'cancelled-popup-request' => null,
        'popup-blocked' => 'Allow pop-ups to sign in with Google.',
        'network-request-failed' => 'Check your connection and try again.',
        'too-many-requests' => 'Too many attempts. Try again later.',
        'missing-google-token' => 'Google could not verify this account.',
        'user-mismatch' => 'Your account changed. Sign in again.',
        _ => 'Request failed. Please try again.',
      };
    } catch (_) {
      return 'Request failed. Please try again.';
    }
  }
}