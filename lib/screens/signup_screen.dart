import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  static final _googleReady = GoogleSignIn.instance.initialize();

  String _email = '';
  String _password = '';
  String? _error;
  bool _signup = true;
  bool _busy = false;

  Future<void> _submit({bool google = false}) async {
    if (_busy) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    final auth = FirebaseAuth.instance;
    String? error;

    try {
      if (google) {
        await _googleReady;

        final account = await GoogleSignIn.instance.authenticate();
        final token = account.authentication.idToken;

        if (token == null) {
          throw StateError('Missing Google ID token');
        }

        await auth.signInWithCredential(
          GoogleAuthProvider.credential(idToken: token),
        );
      } else if (_email.trim().isEmpty || _password.isEmpty) {
        error = 'Enter your email and password.';
      } else if (_signup) {
        await auth.createUserWithEmailAndPassword(
          email: _email.trim(),
          password: _password,
        );
      } else {
        await auth.signInWithEmailAndPassword(
          email: _email.trim(),
          password: _password,
        );
      }
    } on FirebaseAuthException catch (e) {
      error = e.message ?? 'Authentication failed.';
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        error = 'Google sign-in failed. Please try again.';
      }
    } catch (_) {
      error = 'Could not sign in. Please try again.';
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CAGES')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            decoration: const InputDecoration(
              labelText: 'Email',
            ),
            keyboardType: TextInputType.emailAddress,
            onChanged: (value) => _email = value,
          ),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Password',
            ),
            obscureText: true,
            onChanged: (value) => _password = value,
          ),
          const SizedBox(height: 16),
          if (_error != null) Text(_error!),
          if (_busy) const LinearProgressIndicator(),
          FilledButton(
            onPressed: _busy ? null : () => _submit(),
            child: Text(_signup ? 'Create account' : 'Sign in'),
          ),
          OutlinedButton(
            onPressed: _busy ? null : () => _submit(google: true),
            child: const Text('Continue with Google'),
          ),
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                      _signup = !_signup;
                      _error = null;
                    }),
            child: Text(
              _signup
                  ? 'Already have an account? Sign in'
                  : 'Create an account',
            ),
          ),
        ],
      ),
    );
  }
}