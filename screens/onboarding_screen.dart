import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/database_service.dart';
import '../screens/login_signup_screen.dart';
import '../screens/passenger_home_screen.dart';
import 'driver_home_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({Key? key}) : super(key: key);
  static const String route = '/onboarding';

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const LoginSignupScreen();

    return FutureBuilder<bool>(
      future: DatabaseService().checkIfDriver(user.email ?? ''),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return (snapshot.data ?? false)
            ? const DriverHomeScreen()
            : const PassengerHomeScreen();
      },
    );
  }
}
