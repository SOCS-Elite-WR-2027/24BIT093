import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillora/main.dart';
import 'package:skillora/models/app_user.dart';
import 'package:skillora/models/community_request.dart';
import 'package:skillora/models/skill_entry.dart';
import 'package:skillora/models/skill_record.dart';
import 'package:skillora/providers/skillora_provider.dart';
import 'package:skillora/screens/auth/firebase_setup_screen.dart';
import 'package:skillora/services/firebase_error_mapper.dart';
import 'package:skillora/services/seed_data_service.dart';
import 'package:skillora/services/storage_service.dart';
import 'package:skillora/services/summary_service.dart';
import 'package:skillora/theme/app_theme.dart';
import 'package:skillora/utilities/formatters.dart';
import 'package:skillora/utilities/validators.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SkilloraController loads seed data and supports CRUD', () async {
    final controller = SkilloraController();
    await controller.initialize();

    expect(controller.totalSkills, greaterThan(0));
    expect(controller.totalMembers, greaterThan(0));
    expect(controller.totalRequests, greaterThan(0));

    final initialSkillCount = controller.totalSkills;
    final newSkill = SkillRecord(
      id: 'sk-test',
      memberName: 'Nikhil Kumar',
      skillName: 'Bicycle Repair',
      category: 'Home Repair',
      description: 'Fixes flat tires, brakes, and loose chains.',
      neighbourhood: 'Maple Court',
      availability: 'Sundays 10 AM – 1 PM',
      createdAt: DateTime.now(),
    );

    await controller.addSkill(newSkill);
    expect(controller.totalSkills, initialSkillCount + 1);

    await controller.updateSkill(newSkill.copyWith(skillName: 'Bike Tune-up'));
    expect(
      controller.skills.firstWhere((s) => s.id == 'sk-test').skillName,
      'Bike Tune-up',
    );

    await controller.deleteSkill('sk-test');
    expect(controller.totalSkills, initialSkillCount);

    final req = CommunityRequest(
      id: 'rq-test',
      title: 'Fix garden gate latch',
      category: 'Home Repair',
      requestedBy: 'Tara',
      neighbourhood: 'Cedar Lane',
      description: 'Gate latch is loose and needs tightening.',
      createdAt: DateTime.now(),
    );
    await controller.addRequest(req);
    await controller.updateRequestStatus('rq-test', RequestStatus.completed);
    expect(
      controller.requests.firstWhere((r) => r.id == 'rq-test').status,
      RequestStatus.completed,
    );
  });

  testWidgets('Skillora renders Home dashboard and bottom navigation tabs', (tester) async {
    final controller = SkilloraController();
    await controller.initialize();

    await tester.pumpWidget(SkilloraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Skillora'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Directory'), findsOneWidget);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('Members'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Directory'));
    await tester.pumpAndSettle();
    expect(find.text('Skill Directory'), findsOneWidget);

    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();
    expect(find.text('Community Requests'), findsOneWidget);

    await tester.tap(find.text('Members'));
    await tester.pumpAndSettle();
    expect(find.text('Community Members'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Summary'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Community Skill Directory'), findsOneWidget);
  });

  test('Services and utilities work correctly', () async {
    final seedService = SeedDataService();
    final skills = seedService.getInitialSkills();
    final requests = seedService.getInitialRequests();

    final memoryStorage = InMemoryStorageService();
    await memoryStorage.saveSkills(skills);
    await memoryStorage.saveRequests(requests);
    expect((await memoryStorage.loadSkills())?.length, skills.length);
    expect((await memoryStorage.loadRequests())?.length, requests.length);

    final summaryService = SummaryService();
    final report = summaryService.buildTextReport(
      totalMembers: 7,
      skills: skills,
      requests: requests,
    );
    expect(report, contains('SKILLORA'));
    expect(report, contains('SKILLS BY CATEGORY'));
    expect(summaryService.countByCategory(skills), isNotEmpty);
    expect(summaryService.countByNeighbourhood(skills), isNotEmpty);

    expect(Formatters.extractInitials('Ananya Rao'), 'AR');
    expect(Formatters.pluralize(1, 'skill'), '1 skill');
    expect(Formatters.pluralize(3, 'skill'), '3 skills');
    expect(Validators.requiredField('  '), isNotNull);
    expect(
      Validators.minLength('ab', minLength: 3, errorMessage: 'Too short'),
      'Too short',
    );
    expect(
      Validators.minLength('abc', minLength: 3, errorMessage: 'Too short'),
      isNull,
    );
  });

  testWidgets('SkilloraProvider exposes controller to descendants', (tester) async {
    final controller = SkilloraController();
    await controller.initialize();
    SkilloraController? resolved;

    await tester.pumpWidget(
      SkilloraProvider(
        controller: controller,
        child: Builder(
          builder: (context) {
            resolved = SkilloraProvider.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(resolved, same(controller));
  });

  test('Firebase models, 9 categories, search, and error mapper work', () {
    expect(DirectoryCategories.all.length, 9);
    expect(DirectoryCategories.all, containsAll(['Education', 'Technology', 'Agriculture']));

    final user = AppUser(
      uid: 'u1',
      fullName: 'Ananya Rao',
      neighbourhood: 'Maple Court',
      shareContact: false,
      publicContact: '9999999999',
      createdAt: DateTime(2026, 1, 1),
      lastActiveAt: DateTime(2026, 1, 2),
    );
    expect(user.initials, 'AR');
    expect(user.isAdmin, isFalse);
    expect(user.toMap()['publicContact'], '');

    final skill = SkillEntry(
      id: 's1',
      ownerId: 'u1',
      ownerName: 'Ananya Rao',
      skillName: 'Flutter Tutoring',
      category: 'Technology',
      description: 'Teaches Android development basics.',
      experienceLevel: 'Experienced',
      availability: 'Weekends Only',
      neighbourhood: 'Maple Court',
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
    expect(skill.matchesSearch('flutter'), isTrue);
    expect(skill.matchesSearch('ananya'), isTrue);
    expect(skill.matchesSearch('maple'), isTrue);
    expect(skill.matchesSearch('plumbing'), isFalse);

    expect(
      FirebaseErrorMapper.toMessage(FirebaseAuthException(code: 'wrong-password')),
      contains('Incorrect email or password'),
    );
    expect(
      FirebaseErrorMapper.toMessage(FirebaseAuthException(code: 'network-request-failed')),
      contains('internet'),
    );
  });

  testWidgets('FirebaseSetupScreen renders clear configuration instructions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const FirebaseSetupScreen(errorMessage: 'No Firebase app configured.'),
      ),
    );
    expect(find.text('Firebase Setup Required'), findsOneWidget);
    expect(find.textContaining('google-services.json'), findsOneWidget);
  });
}
