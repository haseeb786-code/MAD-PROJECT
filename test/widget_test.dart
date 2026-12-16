import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:asd_care_companion/main.dart';
import 'care_test.dart' show FakeRepository;
void main(){
 testWidgets('profile requires nickname then opens home',(tester)async{
   await tester.pumpWidget(CareApp(repository:FakeRepository()));
   await tester.pumpAndSettle();
   await tester.tap(find.text('Get started'));await tester.pumpAndSettle();
   expect(find.text('Please enter a value'),findsOneWidget);
   await tester.enterText(find.byType(TextFormField),'Demo');
   await tester.tap(find.text('Get started'));await tester.pumpAndSettle();
   expect(find.text('Hello, Demo'),findsOneWidget);
   await tester.tap(find.text('Plan'));await tester.pumpAndSettle();
   expect(find.text('Daily plan'),findsOneWidget);
 });
}
