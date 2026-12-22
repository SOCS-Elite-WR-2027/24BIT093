import 'package:flutter/material.dart';
import 'screens/main_navigation_screen.dart';
import 'state/skillora_controller.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = SkilloraController();
  await controller.initialize();
  runApp(SkilloraApp(controller: controller));
}

/// Root widget for Skillora – Community Skill Directory.
class SkilloraApp extends StatelessWidget {
  final SkilloraController controller;

  const SkilloraApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Skillora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: MainNavigationScreen(controller: controller),
    );
  }
}
