import 'package:flutter/widgets.dart';
import '../services/admin_service.dart';
import '../services/auth_service.dart';
import '../services/community_service.dart';
import '../services/connection_service.dart';
import '../services/notification_service.dart';
import '../services/profile_storage_service.dart';
import '../services/skill_service.dart';
import '../services/user_service.dart';

/// Dependency container holding all Firebase-backed Skillora services.
class SkilloraServices {
  final AuthService auth;
  final UserService users;
  final SkillService skills;
  final ProfileStorageService storage;
  final CommunityService community;
  final ConnectionService connections;
  final NotificationService notifications;
  final AdminService admin;

  SkilloraServices({
    AuthService? auth,
    UserService? users,
    SkillService? skills,
    ProfileStorageService? storage,
    CommunityService? community,
    ConnectionService? connections,
    NotificationService? notifications,
    AdminService? admin,
  })  : auth = auth ?? AuthService(),
        users = users ?? UserService(),
        skills = skills ?? SkillService(),
        storage = storage ?? ProfileStorageService(),
        community = community ?? CommunityService(),
        connections = connections ?? ConnectionService(),
        notifications = notifications ?? NotificationService(),
        admin = admin ?? AdminService();
}

/// Provides [SkilloraServices] cleanly anywhere in the widget tree.
class AppServicesProvider extends InheritedWidget {
  final SkilloraServices services;

  const AppServicesProvider({
    super.key,
    required this.services,
    required super.child,
  });

  static SkilloraServices of(BuildContext context) {
    final widget = context.dependOnInheritedWidgetOfExactType<AppServicesProvider>();
    assert(widget != null, 'AppServicesProvider not found in widget tree.');
    return widget!.services;
  }

  @override
  bool updateShouldNotify(AppServicesProvider oldWidget) =>
      services != oldWidget.services;
}
