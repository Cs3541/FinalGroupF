import 'package:finalgroupf/screens/city_comparison_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/navbar_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/journal_goals_screen.dart';
import '../screens/search_screen.dart';
import '../screens/blackjack_screen.dart';

class AuthGateView extends StatelessWidget {
  const AuthGateView({
    super.key,
    required this.snapshot,
    required this.onRetry,
  });

  final AsyncSnapshot<User?> snapshot;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (snapshot.hasError) {
      return Scaffold(
        body: Center(
          child: FilledButton(
            onPressed: onRetry,
            child: const Text('Retry sign-in check'),
          ),
        ),
      );
    }

    final user = snapshot.data;

    if (user == null) {
      return const SignupScreen();
    }

    final name = user.displayName?.trim() ?? '';

    final profile = ProfileScreen(
      key: ValueKey(user.uid),
      user: user,
    );
    final journal = JournalGoalsScreen();
    final search = const SearchScreen();
    final arcade = const BlackjackScreen();
    final cities = const CityComparisonScreen();

    if (name.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Set up your profile'),
        ),
        body: SafeArea(
          child: profile,
        ),
      );
    }

    return NavbarScreen(
      key: ValueKey(user.uid),
      displayName: name,
      profile: profile,
      journal: journal,
      search: search,
      arcade: arcade,
      cities: cities
    );
  }
}