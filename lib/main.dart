import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import '../screens/auth_gate_screen.dart';
import 'screens/navbar_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // try {
  //   await Firebase.initializeApp();
  // } catch (e) {
  //   debugPrint("Firebase init failed: $e");
  // }

  runApp(const CAGES());
}

class CAGES extends StatelessWidget {
  const CAGES({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CAGES',
      theme: AppTheme.lightTheme,
      home: const NavbarScreen(),
    );
  }
}