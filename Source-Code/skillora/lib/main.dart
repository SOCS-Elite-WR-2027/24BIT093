import 'package:flutter/material.dart';
import 'providers/skillora_provider.dart';
import 'screens/main_navigation_screen.dart';
import 'theme/app_theme.dart';
import 'utilities/app_constants.dart';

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
