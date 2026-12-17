import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:asd_care_companion/main.dart';
import 'package:asd_care_companion/data/store.dart';
import 'care_test.dart' show FakeRepository;

void main() {
  testWidgets('four profiles use one plan with distinct actions', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(CareApp(repository: FakeRepository()));
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final target = find.text(label).last;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }
    Future<void> switchTo(String label) async {
      await tester.tap(find.byTooltip('Switch profile'));
      await tester.pumpAndSettle();
      await tap(label);
    }
    await tap('Parent');
    expect(find.text('Hello, Amina'), findsOneWidget);
    await tap('Load sample records');
    await switchTo('Caretaker');
    await tap('Plan');
    expect(find.text('New activity'), findsNothing);
    expect(find.text('Morning routine'), findsOneWidget);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tap('Journal');
    expect(find.text('New observation'), findsOneWidget);
    await switchTo('Physician');
    expect(find.text('2 of 3 complete'), findsOneWidget);
    await tap('Plan');
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).onChanged,isNull);
    await tap('Journal');
    expect(find.text('New observation'), findsNothing);
    await switchTo('Therapist');
    await tap('Plan');
    expect(find.text('Communication practice'), findsOneWidget);
    expect(find.text('Morning routine'), findsNothing);
    await tap('New activity');
    expect(find.text('Therapy'), findsWidgets);
  });
  test('role names persist separately and sign out clears the session', () async {
    final db = FakeRepository();
    final s = CareState(db);
    await s.initialize();
    await s.signIn(CareRole.parent);
    await s.setProfile('Demo Parent');
    await s.signIn(CareRole.therapist);
    expect(s.profile,'Sara');
    final restored = CareState(db);
    await restored.initialize();
    expect(restored.role,CareRole.therapist);
    await restored.signIn(CareRole.parent);
    expect(restored.profile,'Demo Parent');
    await restored.signOut();
    await restored.initialize();
    expect(restored.profile,isEmpty);
  });
}
