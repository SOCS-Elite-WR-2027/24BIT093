import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/responsive_container.dart';

/// Shown cleanly if Firebase configuration files are not yet added to the project.
class FirebaseSetupScreen extends StatelessWidget {
  final String errorMessage;

  const FirebaseSetupScreen({super.key, required this.errorMessage});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            topPadding: 36,
            bottomPadding: 32,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      gradient: AppDecorations.heroGradient,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(Icons.cloud_off_rounded, color: AppColors.white, size: 34),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Firebase Setup Required',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Skillora connects to Firebase Authentication, Cloud Firestore, and Firebase Storage.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                AppSurfaceCard(
                  padding: const EdgeInsets.all(20),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Complete these steps:',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text('1. Create a project in Firebase Console.'),
                      SizedBox(height: 6),
                      Text('2. Register Android package: com.example.skillora'),
                      SizedBox(height: 6),
                      Text('3. Place google-services.json inside android/app/'),
                      SizedBox(height: 6),
                      Text('4. Enable Email/Password Auth, Cloud Firestore & Storage.'),
                      SizedBox(height: 6),
                      Text('5. Deploy firestore.rules, storage.rules & indexes.'),
                    ],
                  ),
                ),
                if (errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.lightLavender,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderGrey),
                    ),
                    child: Text(
                      errorMessage,
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
