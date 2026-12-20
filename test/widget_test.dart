import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:asd_care_companion/main.dart';
import 'package:asd_care_companion/data/store.dart';
import 'package:asd_care_companion/data/round.dart';
import 'care_test.dart' show FakeRepository;

void main(){
  testWidgets('login masks input and rejects blank passwords',(tester)async{
    await tester.pumpWidget(CareApp(repository:FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Therapist'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).obscureText,isTrue);
    await tester.ensureVisible(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your password'),findsOneWidget);
    expect(find.text('Team practice'),findsNothing);
  });
  test('account separation, locked restart and role permissions',()async{
    final db=FakeRepository();
    final s=CareState(db);
    await s.initialize();
    expect(await s.signIn(CareRole.parent,'Care5732'),isFalse);
    expect(s.profile,isEmpty);
    await expectLater(s.advance(text:'Play',number:3),throwsStateError);
    expect(await s.signIn(CareRole.parent,'Home4826'),isTrue);
    await s.setProfile('Demo Parent');
    await s.addDemo();
    await s.signOut();
    final t=CareState(db);
    await t.initialize();
    expect(t.profile,isEmpty);
    expect(t.names[CareRole.parent],'Demo Parent');
    expect(await t.signIn(CareRole.physician,'View8275'),isTrue);
    await expectLater(t.saveActivity(t.activities.first.withDone(true)),throwsStateError);
    await expectLater(t.deleteActivity(t.activities.first.id!),throwsStateError);
    await expectLater(t.addDemo(),throwsStateError);
  });
  test('full handoff with boundary checks, undo, restart and history',()async{
    final db=FakeRepository();
    var s=CareState(db);
    await s.initialize();
    Future<void> login(CareRole role,String password) async {
      await s.signOut();
      expect(await s.signIn(role,password),isTrue);
    }
    await login(CareRole.parent,'Home4826');
    await expectLater(s.advance(text:'Ball',number:9),throwsArgumentError);
    await s.advance(text:'Pass the ball',number:2);
    await expectLater(s.advance(text:'Wrong role',number:3),throwsStateError);
    await login(CareRole.therapist,'Play6194');
    await expectLater(s.advance(text:'Too short',number:1),throwsArgumentError);
    await s.advance(text:'Take turns',number:3);
    await login(CareRole.caretaker,'Care5732');
    await s.advance();
    await s.advance(result:Outcome.skipped);
    await s.advance(undo:true);
    await s.advance(result:Outcome.independent);
    s=CareState(db);
    await s.initialize();
    expect(s.profile,isEmpty);
    expect(s.current.independent,1);
    await login(CareRole.caretaker,'Care5732');
    await expectLater(s.advance(text:'Early'),throwsStateError);
    await s.advance(result:Outcome.supported);
    await s.advance(result:Outcome.independent);
    await s.advance(text:'Two turns without help');
    expect(s.current.percent,67);
    expect(s.current.reached,isTrue);
    await login(CareRole.physician,'View8275');
    await s.advance(text:'Please share a follow-up next week');
    await login(CareRole.parent,'Home4826');
    await s.advance();
    await s.initialize();
    expect(s.history.single.timeline.length,6);
    expect(s.current.stage,Stage.request);
  });
}
