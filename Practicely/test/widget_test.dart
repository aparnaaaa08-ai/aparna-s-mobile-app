import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:practicely/app/practicely_app.dart';
import 'package:practicely/models/practice_goal.dart';
import 'package:practicely/models/practice_skill.dart';

void main() {
  testWidgets('Practicely starts with the branded splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PracticelyApp());

    expect(find.text('Practicely'), findsOneWidget);
    expect(find.text('Practice with purpose'), findsOneWidget);
    expect(find.byKey(const ValueKey('practicely-logo')), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Log your practice'), findsOneWidget);
  });

  test('PracticeGoal and PracticeSkill round-trip through row maps', () {
    final goal = PracticeGoal(
      id: 7,
      title: 'Weekly Scales',
      skillName: 'Piano',
      targetMinutes: 180,
      period: GoalPeriod.weekly,
      isCompleted: true,
      createdAt: DateTime(2026, 12, 30),
    );
    final goalRoundTrip = PracticeGoal.fromRow({'id': 7, ...goal.toRow()});
    expect(goalRoundTrip.title, 'Weekly Scales');
    expect(goalRoundTrip.skillName, 'Piano');
    expect(goalRoundTrip.targetMinutes, 180);
    expect(goalRoundTrip.period, GoalPeriod.weekly);
    expect(goalRoundTrip.isCompleted, isTrue);

    final skill = PracticeSkill(
      id: 3,
      name: 'Flutter',
      category: 'Coding',
      colorValue: 0xFF6554D9,
      createdAt: DateTime(2026, 12, 30),
    );
    final skillRoundTrip = PracticeSkill.fromRow({'id': 3, ...skill.toRow()});
    expect(skillRoundTrip.name, 'Flutter');
    expect(skillRoundTrip.category, 'Coding');
    expect(skillRoundTrip.colorValue, 0xFF6554D9);
  });
}
