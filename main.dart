import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/driver_provider.dart';
import 'providers/map_provider.dart';
import 'providers/user_provider.dart';

import 'screens/driver_login_screen.dart';
import 'screens/driver_register_screen.dart';
import 'screens/passenger_home_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/map_screen.dart';
import 'screens/login_signup_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/trips_screen.dart';

import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const TaxiApp());
}

class TaxiApp extends StatelessWidget {
  const TaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => MapProvider()),
        ChangeNotifierProvider(create: (_) => DriverProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'رحلة | Rehla',
        theme: theme,

        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ar'),
          Locale('en'),
        ],
        locale: const Locale('ar'),

        initialRoute: OnboardingScreen.route,

        routes: {
          OnboardingScreen.route: (_) => const OnboardingScreen(),
          MapScreen.route: (_) => const MapScreen(),
          LoginSignupScreen.route: (_) => const LoginSignupScreen(),
          TripsScreen.route: (_) => const TripsScreen(),
          DriverLoginScreen.route: (_) => const DriverLoginScreen(),
          ProfileScreen.route: (_) => const ProfileScreen(),
          ForgotPasswordScreen.route: (_) => const ForgotPasswordScreen(),
          PassengerHomeScreen.route: (_) => const PassengerHomeScreen(),
          DriverRegisterScreen.route: (_) => const DriverRegisterScreen(),
        },
      ),
    );
  }
}