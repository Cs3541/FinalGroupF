import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthModel {
  final _auth = FirebaseAuth.instance;
  static final _googleReady = GoogleSignIn.instance.initialize();

  Stream<User?> userChanges() => _auth.userChanges();

  Future<void> signUp(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      await _auth.signInWithPopup(GoogleAuthProvider());
      return;
    }

    await _googleReady;

    final account = await GoogleSignIn.instance.authenticate();
    final token = account.authentication.idToken;

    if (token == null || token.isEmpty) {
      throw FirebaseAuthException(code: 'missing-google-token');
    }

    await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: token),
    );
  }

  Future<void> saveName(String uid, String name) async {
    final user = _auth.currentUser;

    if (user == null || user.uid != uid) {
      throw FirebaseAuthException(code: 'user-mismatch');
    }

    await user.updateDisplayName(name.trim());
  }

  Future<void> logout() async {
    final usesGoogle = _auth.currentUser?.providerData.any(
          (provider) => provider.providerId == 'google.com',
        ) ??
        false;

    if (!kIsWeb && usesGoogle) {
      try {
        await _googleReady;
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        debugPrint('Google session cleanup failed.');
      }
    }

    await _auth.signOut();
  }
}