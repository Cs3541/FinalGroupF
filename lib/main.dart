
//VERY IMPORATANT NOTES FROM GABE FOR TEAM:
// IF YOURE HAVING TROUBLE efficiently view the data within assets/data do the following:
// 1. Install Rainbow CSV extention on your local machine within VS Code,
//  a. IF you cannot find the extention 
//     ive provided the id you can search for : @id:mechatroner.rainbow-csv within the extention marketplace
// 2. Open the data set you want to view
// 3. Look at the bottom left of your VS Code and look for "Align" button
// 4. Click on the "Align" button, this will allow you to better understand the data so it's not so clumped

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