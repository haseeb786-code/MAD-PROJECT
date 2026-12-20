import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:asd_care_companion/main.dart' as app;
void main(){
 IntegrationTestWidgetsFlutterBinding.ensureInitialized();
 testWidgets('Android onboarding, planning, journal and progress', (tester) async {
   Future<void> waitFor(String label) async {
     for(var i=0;i<150 && find.text(label).hitTestable().evaluate().isEmpty;i++){
       await tester.pump(const Duration(milliseconds:100));
     }
     await tester.pumpAndSettle();
     expect(find.text(label).hitTestable(),findsWidgets);
   }
   await app.main();
   await tester.pumpAndSettle();
   for(var i=0;i<100 && find.text('Sign in').evaluate().isEmpty;i++){
     await tester.pump(const Duration(milliseconds:100));
   }
   await tester.enterText(find.byType(TextField),'Home4826');
   await tester.ensureVisible(find.text('Sign in'));
   await tester.pumpAndSettle();
   await tester.tap(find.text('Sign in'));
   for(var i=0;i<300 && find.text('Plan').evaluate().isEmpty;i++){
     await tester.pump(const Duration(milliseconds:100));
   }
   await tester.pumpAndSettle();
   await tester.tap(find.text('Plan'));
   await tester.pumpAndSettle();
   await tester.tap(find.text('New activity'));
   await tester.pumpAndSettle();
   await tester.enterText(find.widgetWithText(TextFormField,'Activity name'),'Demo reading');
   await tester.ensureVisible(find.text('Save activity'));

   await tester.pumpAndSettle();
   await tester.tap(find.text('Save activity'));
   await tester.pumpAndSettle();
   await waitFor('Daily plan');
   expect(find.text('Demo reading'),findsWidgets);
   final tile=find.ancestor(of:find.text('Demo reading').first,matching:find.byType(ListTile));
   final box = find.descendant(of:tile,matching:find.byType(Checkbox));
   await tester.ensureVisible(box);
   await tester.pumpAndSettle();
   await tester.tap(box.hitTestable());
   await tester.pumpAndSettle();
   expect(tester.widget<Checkbox>(find.descendant(of:tile,matching:find.byType(Checkbox))).value,isTrue);

   await tester.tap(find.text('Journal'));
   await tester.pumpAndSettle();
   await tester.tap(find.text('New observation'));await tester.pumpAndSettle();
   await tester.enterText(find.widgetWithText(TextFormField,'Situation or activity'),'Reading together');
   await tester.enterText(find.widgetWithText(TextFormField,'What did you observe?'),'Synthetic example: completed reading activity.');
   await tester.ensureVisible(find.text('Save observation'));
   await tester.pumpAndSettle();
   await tester.tap(find.text('Save observation'));await tester.pumpAndSettle();
   await waitFor('Behavior journal');
   expect(find.text('Reading together'),findsWidgets);

   await tester.tap(find.text('Progress'));await tester.pumpAndSettle();
   expect(find.text('Weekly progress'),findsOneWidget);

   await tester.tap(find.text('Home'));await tester.pumpAndSettle();

 });
}
