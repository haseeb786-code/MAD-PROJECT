import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:asd_care_companion/main.dart' as app;
void main(){
 IntegrationTestWidgetsFlutterBinding.ensureInitialized();
 testWidgets('Android onboarding, activity creation and completion',(tester) async {
   await app.main();
   await tester.pumpAndSettle();
   if(find.text('Get started').evaluate().isNotEmpty){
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
   await tester.tap(find.text('Save activity'));
   await tester.pumpAndSettle();
   expect(find.text('Demo reading'),findsWidgets);
   final tile=find.ancestor(of:find.text('Demo reading').first,matching:find.byType(ListTile));
   await tester.tap(find.descendant(of:tile,matching:find.byType(Checkbox)));
   await tester.pumpAndSettle();
   expect(tester.widget<Checkbox>(find.descendant(of:tile,matching:find.byType(Checkbox))).value,isTrue);
   await tester.tap(find.text('Progress'));await tester.pumpAndSettle();
   expect(find.text('Weekly progress'),findsOneWidget);
   await tester.tap(find.text('Home'));await tester.pumpAndSettle();
 });
}
