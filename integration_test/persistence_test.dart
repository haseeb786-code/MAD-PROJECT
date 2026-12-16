import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:asd_care_companion/data/store.dart';
void main(){
 IntegrationTestWidgetsFlutterBinding.ensureInitialized();
 testWidgets('SQLite records are available to a new repository instance',(tester)async{
   final one=SqliteCareRepository();
   final id=await one.saveActivity(Activity(title:'Integration demo',kind:'Routine',date:dayKey(DateTime.now())));
   final two=SqliteCareRepository();
   try{expect((await two.activities()).any((a)=>a.id==id&&a.title=='Integration demo'),isTrue);}
   finally{await two.removeActivity(id);}
 });
}
