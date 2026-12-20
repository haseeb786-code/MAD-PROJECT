import 'package:flutter_test/flutter_test.dart';
import 'package:asd_care_companion/data/store.dart';
import 'package:asd_care_companion/data/resources.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main(){
 test('activity completion retains other fields',(){
   const a=Activity(id:4,title:'Read',kind:'Routine',date:'2026-12-16');
   final b=a.withDone(true);
   expect(b.done,true);expect(b.id,4);expect(b.title,'Read');
   expect(Activity.fromMap({'id':4,...b.toMap()}).done,true);
 });
 test('date keys sort and pad single digits',(){
   expect(dayKey(DateTime(2026,1,2)),'2026-01-02');
 });
 test('empty completion is zero and weekly totals use matching dates',(){
   final state=CareState(FakeRepository());
   expect(state.completion(DateTime(2026,12,16)),0);
   state.activities=const [
     Activity(title:'Read',kind:'Routine',date:'2026-12-16',done:true),
     Activity(title:'Walk',kind:'Routine',date:'2026-12-16'),
     Activity(title:'Other',kind:'Routine',date:'2026-12-17',done:true),
   ];
   expect(state.completion(DateTime(2026,12,16)),0.5);
 });
 test('API parses results',()async{
   final client=MockClient((_)async=>http.Response('{"docs":[{"title":"Example","author_name":["Author"]}]}',200));
   final list=await ResourceService(client).fetch();expect(list.single.title,'Example');
 });
 test('API failure throws for offline UI fallback',()async{
   final client=MockClient((_)async=>http.Response('',503));
   await expectLater(ResourceService(client).fetch(),throwsStateError);
 });
 test('state reload after mutation',()async{
   final repo=FakeRepository();final state=CareState(repo);
   await state.initialize();await state.signIn(CareRole.parent,'Home4826');await state.setProfile('Demo');
   await state.saveActivity(const Activity(title:'Read',kind:'Routine',date:'2026-12-16'));
   expect(state.activities.length,1);
   await state.deleteActivity(state.activities.first.id!);expect(state.activities,isEmpty);
 });
}
class FakeRepository implements CareRepository {
 final items=<Activity>[];
 final journal=<Observation>[];
 final settings=<String,String>{};
 int next=1;
 @override Future<List<Activity>> activities()async=>List.of(items);
 @override Future<List<Observation>> observations()async=>List.of(journal);
 @override Future<String?> getSetting(String key)async=>settings[key];
 @override Future<void> setSetting(String key,String value)async{settings[key]=value;}
 @override Future<int> saveActivity(Activity a)async{
   final id=a.id??next++;
   items.removeWhere((v)=>v.id==id);
   items.add(Activity(id:id,title:a.title,kind:a.kind,date:a.date,time:a.time,note:a.note,done:a.done));return id;
 }
 @override Future<void> removeActivity(int id)async{items.removeWhere((v)=>v.id==id);}
 @override Future<void> saveObservation(Observation a)async{journal.add(a);}
 @override Future<void> removeObservation(int id)async{journal.removeWhere((v)=>v.id==id);}
}
