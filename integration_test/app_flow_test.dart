import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:asd_care_companion/main.dart' as app;
void main(){
 final binding=IntegrationTestWidgetsFlutterBinding.ensureInitialized();
 testWidgets('Android onboarding, planning, journal and progress', (tester) async {
   await app.main();
   await tester.pumpAndSettle();
   await binding.convertFlutterSurfaceToImage();
   await tester.pumpAndSettle();
   Future<void> capture(String name) async {
     await tester.pumpAndSettle();
     await binding.takeScreenshot(name);
   }
   if(find.text('Get started').evaluate().isNotEmpty){
     await capture('01-onboarding');
     await tester.enterText(find.byType(TextFormField),'Demo caregiver');
     await tester.tap(find.text('Get started'));
     await tester.pumpAndSettle();
   }
   await tester.tap(find.text('Plan'));
   await tester.pumpAndSettle();
   await tester.tap(find.text('New activity'));
   await tester.pumpAndSettle();
   await tester.enterText(find.widgetWithText(TextFormField,'Activity name'),'Demo reading');
   await tester.ensureVisible(find.text('Save activity'));
   await capture('02-activity-editor');
   await tester.tap(find.text('Save activity'));
   await tester.pumpAndSettle();
   expect(find.text('Demo reading'),findsWidgets);
   final tile=find.ancestor(of:find.text('Demo reading').first,matching:find.byType(ListTile));
   await tester.tap(find.descendant(of:tile,matching:find.byType(Checkbox)));
   await tester.pumpAndSettle();
   expect(tester.widget<Checkbox>(find.descendant(of:tile,matching:find.byType(Checkbox))).value,isTrue);
   await capture('03-daily-plan');
   await tester.tap(find.text('Journal'));
   await tester.pumpAndSettle();
   await tester.tap(find.text('New observation'));await tester.pumpAndSettle();
   await tester.enterText(find.widgetWithText(TextFormField,'Situation or activity'),'Reading together');
   await tester.enterText(find.widgetWithText(TextFormField,'What did you observe?'),'Synthetic example: completed reading activity.');
   await tester.ensureVisible(find.text('Save observation'));
   await tester.tap(find.text('Save observation'));await tester.pumpAndSettle();
   expect(find.text('Reading together'),findsWidgets);
   await capture('04-journal');
   await tester.tap(find.text('Progress'));await tester.pumpAndSettle();
   expect(find.text('Weekly progress'),findsOneWidget);
   await capture('05-progress');
   await tester.tap(find.text('Home'));await tester.pumpAndSettle();
   await capture('06-dashboard');
 });
}
