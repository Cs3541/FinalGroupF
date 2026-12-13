import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../presenters/auth_presenter.dart';
import '../views/auth_gate_view.dart';

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  final _presenter = AuthPresenter();

  late Stream<User?> _auth = _presenter.userChanges();

  void _retry() {
    setState(() {
      _auth = _presenter.userChanges();
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _auth,
      builder: (context, snapshot) => AuthGateView(
        snapshot: snapshot,
        onRetry: _retry,
      ),
    );
  }
}