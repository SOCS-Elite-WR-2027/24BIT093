import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'providers/app_services_provider.dart';
import 'providers/skillora_provider.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/auth/firebase_setup_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'theme/app_theme.dart';
import 'utilities/app_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? firebaseError;
  try {
    await Firebase.initializeApp();
  } catch (e) {
    firebaseError = e.toString();
  }

  if (firebaseError != null) {
    runApp(
      MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: FirebaseSetupScreen(errorMessage: firebaseError),
      ),
    );
    return;
  }

  runApp(
    AppServicesProvider(
      services: SkilloraServices(),
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    ),
  );
}

/// Legacy local-storage root widget preserved for offline compatibility & widget tests.
class SkilloraApp extends StatelessWidget {
  final SkilloraController controller;

  const SkilloraApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SkilloraProvider(
      controller: controller,
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: MainNavigationScreen(controller: controller),
      ),
    );
  }
}
