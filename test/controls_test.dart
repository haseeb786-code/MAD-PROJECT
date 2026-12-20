import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:asd_care_companion/data/store.dart';
import 'package:asd_care_companion/data/reminders.dart';
import 'package:asd_care_companion/ui/screens.dart';
import 'package:asd_care_companion/main.dart';
import 'care_test.dart' show FakeRepository;

class MemoryJournal extends FakeRepository {
  @override Future<void> saveObservation(Observation item) async {
    final id=item.id??next++;
    journal.removeWhere((a)=>a.id==id);
    journal.add(Observation.fromMap({'id':id,...item.toMap()}));
  }
}

void main(){
  Future<CareState> home(WidgetTester t,{CareRole role=CareRole.parent})async{
    await t.binding.setSurfaceSize(const Size(440,1100));
    addTearDown(()=>t.binding.setSurfaceSize(null));
    final s=CareState(MemoryJournal());
    await s.initialize();
    // This UI fixture starts after sign-in. Other suites verify real passwords.
    s.profile='Amina';
    await s.addDemo();
    s.role=role;
    s.profile=role.nickname;
    await t.pumpWidget(ChangeNotifierProvider.value(value:s,child:const MaterialApp(home:Gate())));
    await t.pumpAndSettle();
    return s;
  }
  Future<void> touch(WidgetTester t,Finder f)async{
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }
  Future<void> tap(WidgetTester t,String label)=>touch(t,find.text(label).last);
  testWidgets('day and category filters, empty state and activity validation',(t)async{
    await home(t);
    await tap(t,'Plan');
    await tap(t,'Therapy');
    expect(find.text('Morning routine'),findsNothing);
    expect(find.text('Communication practice'),findsOneWidget);
    await touch(t,find.byTooltip('Next day'));
    expect(find.text('No activities for this date and filter.'),findsOneWidget);
    await touch(t,find.byTooltip('Previous day'));
    expect(find.text('Communication practice'),findsOneWidget);
    await tap(t,'New activity');
    await tap(t,'Save activity');
    expect(find.text('Please enter a value'),findsOneWidget);
  });
  testWidgets('journal required fields, edit, cancel and confirm deletion',(t)async{
    final s=await home(t);
    await tap(t,'Journal');
    await tap(t,'New observation');
    await tap(t,'Save observation');
    expect(find.text('Please enter a value'),findsNWidgets(2));
    await t.pageBack();
    await t.pumpAndSettle();
    await touch(t,find.byType(PopupMenuButton<String>).first);
    await tap(t,'Edit');
    await t.enterText(find.byType(TextFormField).first,'Updated entry');
    await tap(t,'Save observation');
    expect(s.observations.single.context,'Updated entry');
    for(final choice in ['Cancel','Delete']){
      await touch(t,find.byType(PopupMenuButton<String>).first);
      await tap(t,'Delete');
      await tap(t,choice);
      expect(s.observations.length,choice=='Cancel'?1:0);
    }
  });
  testWidgets('nickname validation, local save and sign out',(t) async {
    final s=await home(t);
    await touch(t,find.byTooltip('Resources and settings'));
    await tap(t,'Amina');
    await t.enterText(find.byType(TextFormField),' ');
    await tap(t,'Save');
    expect(find.text('Please enter a value'),findsOneWidget);
    await t.enterText(find.byType(TextFormField),'Alex');
    await tap(t,'Save');
    expect(s.names[CareRole.parent],'Alex');
    await tap(t,'Sign out');
    expect(find.text('Welcome back'),findsOneWidget);
  });
  testWidgets('physician controls respect permissions',(t)async{
    await home(t,role:CareRole.physician);
    await tap(t,'Plan');
    expect(t.widget<Checkbox>(find.byType(Checkbox).first).onChanged,isNull);
    expect(find.text('New activity'),findsNothing);
    await tap(t,'Journal');
    expect(find.text('New observation'),findsNothing);
  });
  testWidgets('caretaker can complete tasks without intake access',(t)async{
    final s=await home(t,role:CareRole.caretaker);
    expect(find.text('Case review'),findsNothing);
    await tap(t,'Plan');
    await touch(t,find.byType(Checkbox).first);
    expect(s.activities.where((a)=>a.done).length,2);
    expect(find.text('New activity'),findsNothing);
  });
  testWidgets('therapy filter and fixed category for therapist',(t)async{
    await home(t,role:CareRole.therapist);
    await tap(t,'Plan');
    expect(find.text('Morning routine'),findsNothing);
    await tap(t,'New activity');
    expect(t.widget<DropdownButtonFormField<String>>(find.byType(DropdownButtonFormField<String>)).onChanged,isNull);
  });
  test('unavailable reminder cannot claim success',() async {
    expect(await Reminders.schedule(const Activity(title:'Game',kind:'Routine',date:'2000-01-01')),isFalse);
  });
}
