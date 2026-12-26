import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../providers/app_services_provider.dart';
import '../../theme/app_theme.dart';
import '../shell/skillora_shell.dart';
import 'login_screen.dart';

/// Protects authenticated screens using FirebaseAuth.authStateChanges.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppServicesProvider.of(context);

    return StreamBuilder<User?>(
      stream: services.auth.authStateChanges,
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primaryPurple),
            ),
          );
        }

        final firebaseUser = authSnap.data;
        if (firebaseUser == null) {
          return const LoginScreen();
        }

        return StreamBuilder<AppUser?>(
          stream: services.users.watchUser(firebaseUser.uid),
          builder: (context, userSnap) {
            if (userSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(color: AppColors.primaryPurple),
                ),
              );
            }

            final profile = userSnap.data ??
                AppUser(
                  uid: firebaseUser.uid,
                  fullName: firebaseUser.displayName ?? 'Skillora Member',
                  neighbourhood: '',
                  createdAt: DateTime.now(),
                  lastActiveAt: DateTime.now(),
                );

            return SkilloraShell(currentUser: profile);
          },
        );
      },
    );
  }
}
