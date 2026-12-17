import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:asd_care_companion/main.dart' as app;
void main(){
 IntegrationTestWidgetsFlutterBinding.ensureInitialized();
 testWidgets('Android onboarding, planning, journal and progress', (tester) async {
   await app.main();
   await tester.pumpAndSettle();
   if(find.text('Parent').evaluate().isNotEmpty && find.text('Choose a profile').evaluate().isNotEmpty){
     await tester.tap(find.text('Parent'));
     await tester.pumpAndSettle();
   }
   await tester.tap(find.text('Plan'));
   await tester.pumpAndSettle();
   await tester.tap(find.text('New activity'));
   await tester.pumpAndSettle();
   await tester.enterText(find.widgetWithText(TextFormField,'Activity name'),'Demo reading');
   await tester.ensureVisible(find.text('Save activity'));

   await tester.pumpAndSettle();
   await tester.tap(find.text('Save activity'));
   await tester.pumpAndSettle();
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
   expect(find.text('Reading together'),findsWidgets);

   await tester.tap(find.text('Progress'));await tester.pumpAndSettle();
   expect(find.text('Weekly progress'),findsOneWidget);

   await tester.tap(find.text('Home'));await tester.pumpAndSettle();

 });
}
