import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillora/main.dart';
import 'package:skillora/models/community_request.dart';
import 'package:skillora/models/skill_record.dart';
import 'package:skillora/state/skillora_controller.dart';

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
}
