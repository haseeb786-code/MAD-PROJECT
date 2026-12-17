import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../data/store.dart';
import '../data/resources.dart';
import '../data/reminders.dart';

const teal=Color(0xff236b60);
const ink=Color(0xff173a35);
void message(BuildContext context,String text){
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(text)));
}
Future<void> safe(BuildContext context,Future<void> Function() action) async {
  try {await action();}
  catch (_) {if(context.mounted) message(context,'Could not save the change. Please retry.');}
}
String? requiredText(String? value)=>value==null||value.trim().isEmpty?'Please enter a value':null;
String pretty(DateTime d)=>'${['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][d.weekday-1]}, ${d.day} ${['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.month-1]}';
Widget heading(BuildContext context,String title,String description)=>Column(
 crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text(title,style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.bold,color:ink)),
 const SizedBox(height:6),Text(description,style:Theme.of(context).textTheme.bodyLarge)]);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  static const icons = [Icons.family_restroom, Icons.volunteer_activism_outlined,
    Icons.medical_services_outlined, Icons.self_improvement];
  @override
  Widget build(BuildContext context) {
    final state = context.watch<CareState>();
    return Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Row(children: [Icon(Icons.favorite_outline, color: teal),
            SizedBox(width: 8), Text('Care Companion', style: TextStyle(color: teal, fontWeight: FontWeight.bold))]),
          const SizedBox(height: 18),
          heading(context, 'Choose a profile', 'Tap a role to sign in to the shared demo.'),
          const SizedBox(height: 12),
          for (final role in CareRole.values)
            Card(child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              leading: CircleAvatar(backgroundColor: const Color(0xffd9eee7),
                child: Icon(icons[role.index], color: teal)),
              title: Text(role.label, style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
              subtitle: Text('${state.names[role] ?? role.nickname} · ${role.summary}'),
              trailing: const Icon(Icons.chevron_right, size: 18),
              onTap: state.busy ? null : () => safe(context, () => state.signIn(role)),
            )),
          const SizedBox(height: 12),
          const Text('Local demo only. All roles share fictional records on this device.',
            textAlign: TextAlign.center, style: TextStyle(color: ink, fontSize: 13)),
        ])),
    ))));
  }
}

class HomeScreen extends StatefulWidget{
 const HomeScreen({super.key});
 @override State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>{
 int selected=0;
 @override Widget build(BuildContext context)=>Scaffold(
 appBar:AppBar(title:Text(context.watch<CareState>().role.label,style:const TextStyle(fontWeight:FontWeight.w700)),actions:[
 IconButton(tooltip:'Switch profile',icon:const Icon(Icons.switch_account_outlined),onPressed:context.watch<CareState>().busy?null:()=>safe(context,context.read<CareState>().signOut)),
 IconButton(tooltip:'Resources and settings',icon:const Icon(Icons.settings_outlined),onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>const SettingsScreen())))]),
 body:IndexedStack(index:selected,children:[Dashboard(onNavigate:(i)=>setState(()=>selected=i)),const ActivityScreen(),const JournalScreen(),const ProgressScreen()]),
 bottomNavigationBar:NavigationBar(selectedIndex:selected,onDestinationSelected:(i)=>setState(()=>selected=i),destinations:const [
 NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home),label:'Home'),
 NavigationDestination(icon:Icon(Icons.event_note_outlined),selectedIcon:Icon(Icons.event_note),label:'Plan'),
 NavigationDestination(icon:Icon(Icons.book_outlined),selectedIcon:Icon(Icons.book),label:'Journal'),
 NavigationDestination(icon:Icon(Icons.bar_chart_outlined),selectedIcon:Icon(Icons.bar_chart),label:'Progress')]));
}
class Dashboard extends StatelessWidget{
 final ValueChanged<int> onNavigate;
 const Dashboard({super.key,required this.onNavigate});
 @override Widget build(BuildContext context){
 final state=context.watch<CareState>();final today=state.forDay(DateTime.now());final count=today.where((a)=>a.done).length;
 return ListView(padding:const EdgeInsets.all(20),children:[
 heading(context,'Hello, ${state.profile}', '${pretty(DateTime.now())} · ${state.role.summary}'),
 if(state.role==CareRole.physician) ...[
   const SizedBox(height:12),
   Card(child:ListTile(leading:const Icon(Icons.visibility_outlined),title:const Text('Read-only review'),
     subtitle:Text('${state.observations.length} journal entries • ${state.activities.where((a)=>a.kind=="Therapy" && a.done).length} completed sessions overall'))),
 ],
 if(state.role==CareRole.therapist)
   Text('Therapy today: ${today.where((a)=>a.kind=="Therapy" && a.done).length} of ${today.where((a)=>a.kind=="Therapy").length} complete'),
 const SizedBox(height:20),Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(color:teal,borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 const Text('Today’s progress',style:TextStyle(color:Colors.white70,fontSize:16)),
 const SizedBox(height:10),Text('$count of ${today.length} complete',style:const TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.bold)),
 const SizedBox(height:14),LinearProgressIndicator(value:state.completion(DateTime.now()),color:Colors.white,backgroundColor:Colors.white24,minHeight:8),
 const SizedBox(height:12),const Text('Small steps, at your own pace.',style:TextStyle(color:Colors.white))
 ])),const SizedBox(height:18),
 Row(children:[Expanded(child:FilledButton.tonalIcon(onPressed:()=>onNavigate(state.role==CareRole.physician?3:1),icon:const Icon(Icons.add_task),label:Text(state.role==CareRole.physician?'Progress':state.role.canPlan?'Plan activity':'View tasks'))),const SizedBox(width:10),
 Expanded(child:FilledButton.tonalIcon(onPressed:()=>onNavigate(2),icon:const Icon(Icons.edit_note),label:const Text('Journal')))]),
 const SizedBox(height:24),Text('Today’s plan',style:Theme.of(context).textTheme.titleLarge),
 if(today.isEmpty) Card(child:Padding(padding:const EdgeInsets.all(20),child:Column(children:[
 const Text('Nothing planned for today.'),if(state.role.canPlan) TextButton(onPressed:()=>onNavigate(1),child:const Text('Add an activity')),
 if(state.role==CareRole.parent) TextButton(onPressed:state.busy?null:()=>safe(context,state.addDemo),child:const Text('Load sample records'))])))
 else ...today.map((a)=>ActivityTile(item:a)),
 const SizedBox(height:16),OutlinedButton.icon(onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>const ResourceScreen())),icon:const Icon(Icons.library_books_outlined),label:const Text('Explore educational resources'))
 ]);
 }
}

class ActivityScreen extends StatefulWidget{
 const ActivityScreen({super.key});
 @override State<ActivityScreen> createState()=>_ActivityScreenState();
}
class _ActivityScreenState extends State<ActivityScreen>{
 DateTime date=DateTime.now();String filter='All';
 @override void initState(){super.initState();if(context.read<CareState>().role==CareRole.therapist){filter='Therapy';}}
 @override Widget build(BuildContext context){
 final s=context.watch<CareState>();final all=s.forDay(date).where((a)=>filter=='All'||a.kind==filter).toList();
 return ListView(padding:const EdgeInsets.all(20),children:[
 heading(context,'Daily plan','Organize routines and therapy activities.'),
 const SizedBox(height:16),Row(children:[
 IconButton(tooltip:'Previous day',onPressed:()=>setState(()=>date=DateTime(date.year,date.month,date.day-1)),icon:const Icon(Icons.chevron_left)),
 Expanded(child:OutlinedButton(onPressed:() async {final now=DateTime.now();final d=await showDatePicker(context:context,initialDate:date,firstDate:DateTime(now.year-5),lastDate:DateTime(now.year+5));if(d!=null&&mounted)setState(()=>date=d);},child:Text(pretty(date)))),
 IconButton(tooltip:'Next day',onPressed:()=>setState(()=>date=DateTime(date.year,date.month,date.day+1)),icon:const Icon(Icons.chevron_right)),
 ]),
 const SizedBox(height:10),Wrap(spacing:8,children:['All','Routine','Therapy'].map((v)=>ChoiceChip(label:Text(v),selected:filter==v,onSelected:(_)=>setState(()=>filter=v))).toList()),
 const SizedBox(height:10),if(s.role.canPlan) FilledButton.icon(onPressed:s.busy?null:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>ActivityEditor(date:date))),icon:const Icon(Icons.add),label:const Text('New activity')),
 const SizedBox(height:12),
 if(all.isEmpty) const Card(child:Padding(padding:EdgeInsets.all(24),child:Text('No activities for this date and filter.')))
 else ...all.map((a)=>ActivityTile(item:a)),
 ]);
 }
}

class ActivityTile extends StatelessWidget{
 final Activity item;const ActivityTile({super.key,required this.item});
 @override Widget build(BuildContext context){
 final s=context.watch<CareState>();
 return Card(child:ListTile(
 leading:Checkbox(value:item.done,onChanged:s.busy||!s.role.canCheck(item.kind)?null:(v)=>safe(context,() async{
 await s.saveActivity(item.withDone(v??false));
 if(v==true){try{await Reminders.cancel(item.id!);}catch(_){if(context.mounted)message(context,'Saved; reminder could not be canceled.');}}
 })),
 title:Text(item.title,style:TextStyle(fontWeight:FontWeight.w600,decoration:item.done?TextDecoration.lineThrough:null)),
 subtitle:Text('${item.time} · ${item.kind}'),
 trailing:!s.role.manages(item.kind)?null:PopupMenuButton<String>(onSelected:(value) async{
 if(value=='edit'&&context.mounted){await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>ActivityEditor(date:DateTime.parse(item.date),item:item)));}
 if(value=='remind'){try{final ok=await Reminders.schedule(item);if(context.mounted)message(context,ok?'Reminder requested. Android may deliver it later.':'Reminder unavailable or activity time has passed.');}catch(_){if(context.mounted)message(context,'Could not schedule reminder.');}}
 if(value=='delete'&&context.mounted){final ok=await confirmDelete(context);if(ok&&context.mounted)await safe(context,() async{await s.deleteActivity(item.id!);try{await Reminders.cancel(item.id!);}catch(_){if(context.mounted)message(context,'Deleted; reminder cancellation failed.');}});}
 },itemBuilder:(_)=>[
 const PopupMenuItem(value:'edit',child:Text('Edit')),
 if(!item.done)const PopupMenuItem(value:'remind',child:Text('Set reminder')),
 const PopupMenuItem(value:'delete',child:Text('Delete'))])));
 }
}
Future<bool> confirmDelete(BuildContext context) async => await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Delete this record?'),content:const Text('This action cannot be undone.'),actions:[
 TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
 FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Delete'))]))??false;

class ActivityEditor extends StatefulWidget{
 final DateTime date;final Activity? item;const ActivityEditor({super.key,required this.date,this.item});
 @override State<ActivityEditor> createState()=>_ActivityEditorState();
}
class _ActivityEditorState extends State<ActivityEditor>{
 final form=GlobalKey<FormState>();late final TextEditingController title,note;late String kind;late TimeOfDay time;
 @override void initState(){super.initState();final a=widget.item;title=TextEditingController(text:a?.title);note=TextEditingController(text:a?.note);kind=a?.kind??(context.read<CareState>().role==CareRole.therapist?'Therapy':'Routine');final t=(a?.time??'09:00').split(':');time=TimeOfDay(hour:int.parse(t[0]),minute:int.parse(t[1]));}
 @override void dispose(){title.dispose();note.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.item==null?'New activity':'Edit activity')),
 body:Form(key:form,child:ListView(padding:const EdgeInsets.all(20),children:[
 Text(pretty(widget.date),style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:16),
 TextFormField(controller:title,validator:requiredText,maxLength:80,decoration:const InputDecoration(labelText:'Activity name')),
 const SizedBox(height:12),DropdownButtonFormField<String>(value:kind,decoration:const InputDecoration(labelText:'Category'),items:['Routine','Therapy'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:context.watch<CareState>().role==CareRole.therapist?null:(v)=>setState(()=>kind=v!)),
 const SizedBox(height:16),OutlinedButton.icon(onPressed:() async {final t=await showTimePicker(context:context,initialTime:time);if(t!=null&&mounted)setState(()=>time=t);},icon:const Icon(Icons.schedule),label:Text(time.format(context))),
 const SizedBox(height:16),TextFormField(controller:note,maxLines:3,maxLength:400,decoration:const InputDecoration(labelText:'Optional notes')),
 FilledButton(onPressed:context.watch<CareState>().busy?null:() async{
 if(!form.currentState!.validate())return;
 final s=context.read<CareState>();
 await safe(context,() async {final value=Activity(id:widget.item?.id,title:title.text.trim(),kind:kind,date:dayKey(widget.date),time:'${time.hour.toString().padLeft(2,'0')}:${time.minute.toString().padLeft(2,'0')}',note:note.text.trim(),done:widget.item?.done??false);
 await s.saveActivity(value);
 if(widget.item?.id!=null){try{await Reminders.cancel(widget.item!.id!);}catch(_){if(context.mounted)message(context,'Saved; existing reminder may still be active.');}}
 if(context.mounted)Navigator.pop(context);
 });
 },child:const Text('Save activity'))
 ])));
}

class JournalScreen extends StatelessWidget{
 const JournalScreen({super.key});
 @override Widget build(BuildContext context){final s=context.watch<CareState>();
 return ListView(padding:const EdgeInsets.all(20),children:[
 heading(context,'Behavior journal','Capture descriptive observations without interpretations.'),
 const SizedBox(height:16),if(s.role.canLog) FilledButton.icon(onPressed:s.busy?null:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>const ObservationEditor())),icon:const Icon(Icons.add),label:const Text('New observation')),
 const SizedBox(height:16),
 if(s.observations.isEmpty)const Card(child:Padding(padding:EdgeInsets.all(24),child:Text('No observations yet.')))
 else ...s.observations.map((o)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Row(children:[Expanded(child:Text(o.context,style:Theme.of(context).textTheme.titleMedium)),if(s.role==CareRole.parent) PopupMenuButton<String>(onSelected:(v)async{
 if(v=='edit'&&context.mounted)await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>ObservationEditor(item:o)));
 if(v=='delete'&&context.mounted&&await confirmDelete(context)&&context.mounted)await safe(context,()=>s.deleteObservation(o.id!));
 },itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))])]),
 Text('${o.date} · ${o.mood}',style:const TextStyle(color:teal)),const SizedBox(height:8),Text(o.note)
 ]))))
 ]);}
}
class ObservationEditor extends StatefulWidget{
 final Observation? item;const ObservationEditor({super.key,this.item});
 @override State<ObservationEditor> createState()=>_ObservationEditorState();
}
class _ObservationEditorState extends State<ObservationEditor>{
 final form=GlobalKey<FormState>();late final TextEditingController situation,note;late String mood;
 @override void initState(){super.initState();situation=TextEditingController(text:widget.item?.context);note=TextEditingController(text:widget.item?.note);mood=widget.item?.mood??'Not specified';}
 @override void dispose(){situation.dispose();note.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Observation')),body:Form(key:form,child:ListView(padding:const EdgeInsets.all(20),children:[
 const Text('Use synthetic details. Record what happened, not a diagnosis.'),const SizedBox(height:16),
 TextFormField(controller:situation,validator:requiredText,maxLength:80,decoration:const InputDecoration(labelText:'Situation or activity')),
 const SizedBox(height:12),DropdownButtonFormField<String>(value:mood,decoration:const InputDecoration(labelText:'Observed mood'),items:['Not specified','Calm','Happy','Distressed','Tired','Other'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>mood=v!)),
 const SizedBox(height:16),TextFormField(controller:note,validator:requiredText,maxLength:600,maxLines:5,decoration:const InputDecoration(labelText:'What did you observe?')),
 FilledButton(onPressed:context.watch<CareState>().busy?null:() async {
   if (form.currentState!.validate()) {
     await safe(context,()async{
       await context.read<CareState>().saveObservation(Observation(id:widget.item?.id,date:widget.item?.date??dayKey(DateTime.now()),context:situation.text.trim(),mood:mood,note:note.text.trim()));
       if(context.mounted)Navigator.pop(context);
     });
   }
 },child:const Text('Save observation'))
 ])));
}

class ProgressScreen extends StatelessWidget{
 const ProgressScreen({super.key});
 @override Widget build(BuildContext context){
 final s=context.watch<CareState>();final now=DateTime.now();
 final days=List.generate(7,(i)=>DateTime(now.year,now.month,now.day-6+i));
 final entries=days.expand(s.forDay).toList();final done=entries.where((a)=>a.done).length;
 final observations=s.observations.where((o)=>days.any((d)=>dayKey(d)==o.date)).length;
 return ListView(padding:const EdgeInsets.all(20),children:[
 heading(context,'Weekly progress','A seven-day view of recorded activities.'),const SizedBox(height:20),
 Card(child:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text('$done / ${entries.length}',style:Theme.of(context).textTheme.displaySmall?.copyWith(color:teal,fontWeight:FontWeight.bold)),
 const Text('Activities completed'),const SizedBox(height:24),
 ...days.map((d){final a=s.forDay(d);final n=a.where((v)=>v.done).length;return Padding(padding:const EdgeInsets.symmetric(vertical:7),child:Row(children:[
 SizedBox(width:58,child:Text(pretty(d).split(',').first)),
 Expanded(child:Semantics(label:'$n of ${a.length} completed',child:LinearProgressIndicator(value:s.completion(d),minHeight:14,borderRadius:BorderRadius.circular(8)))),
 SizedBox(width:55,child:Text('$n/${a.length}',textAlign:TextAlign.end))
 ]));}),
 ]))),Card(child:ListTile(leading:const Icon(Icons.book_outlined),title:const Text('Journal observations'),trailing:Text('$observations',style:const TextStyle(fontSize:23,fontWeight:FontWeight.bold)))),
 const SizedBox(height:12),const Text('These summaries reflect recorded entries only. They do not measure clinical improvement.')
 ]);}
}

class ResourceScreen extends StatefulWidget{
 const ResourceScreen({super.key});
 @override State<ResourceScreen> createState()=>_ResourceScreenState();
}
class _ResourceScreenState extends State<ResourceScreen>{
 final client=http.Client();late Future<List<Resource>> future;
 @override void initState(){super.initState();future=ResourceService(client).fetch();}
 @override void dispose(){client.close();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Resources')),body:FutureBuilder<List<Resource>>(future:future,builder:(context,snapshot){
 return ListView(padding:const EdgeInsets.all(20),children:[
 heading(context,'Reading shelf','Book discovery via Open Library. Listings are not endorsed medical advice.'),const SizedBox(height:16),
 if(snapshot.connectionState==ConnectionState.waiting)const Center(child:CircularProgressIndicator())
 else ...[
 if(snapshot.hasError) ...[const Text('Online catalog unavailable. Offline suggestions are shown.'),TextButton(onPressed:()=>setState(()=>future=ResourceService(client).fetch()),child:const Text('Retry'))],
 if(snapshot.hasData&&snapshot.data!.isEmpty)const Text('No books found.'),
 ...(snapshot.data??ResourceService.fallback).map((r)=>Card(child:ListTile(leading:const Icon(Icons.menu_book_outlined),title:Text(r.title),subtitle:Text(r.author))))
 ]
 ]);}));
}

class SettingsScreen extends StatelessWidget{
 const SettingsScreen({super.key});
 @override Widget build(BuildContext context){final state=context.watch<CareState>();return Scaffold(appBar:AppBar(title:const Text('Settings')),body:ListView(padding:const EdgeInsets.all(20),children:[
 heading(context,'Your preferences','Manage your local demonstration profile.'),const SizedBox(height:16),
 Card(child:ListTile(leading:const Icon(Icons.person_outline),title:Text(state.profile),subtitle:Text('${state.role.label} nickname'),trailing:const Icon(Icons.edit_outlined),onTap:()async{
 final newName=await showDialog<String>(context:context,builder:(_)=>ProfileDialog(initial:state.profile));
 if(newName!=null&&context.mounted)await safe(context,()=>state.setProfile(newName));
 })),
 Card(child:ListTile(leading:const Icon(Icons.logout),title:const Text('Sign out'),onTap:state.busy?null:() async {
   await safe(context,state.signOut);
   if(context.mounted && state.profile.isEmpty){Navigator.pop(context);}
 })),
 Card(child:ListTile(leading:const Icon(Icons.library_books_outlined),title:const Text('Educational resources'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>const ResourceScreen())))),
 const Card(child:ListTile(leading:Icon(Icons.storage),title:Text('Local storage'),subtitle:Text('Records are saved on this device. No account or cloud sync.'))),
 const Card(child:ListTile(leading:Icon(Icons.info_outline),title:Text('About this app'),subtitle:Text('SE4192 academic demo. Use synthetic records only. Not a clinical tool.'))),
 ]));}
}
class ProfileDialog extends StatefulWidget{
 final String initial;const ProfileDialog({super.key,required this.initial});
 @override State<ProfileDialog> createState()=>_ProfileDialogState();
}
class _ProfileDialogState extends State<ProfileDialog>{
 final form=GlobalKey<FormState>();late final TextEditingController controller;
 @override void initState(){super.initState();controller=TextEditingController(text:widget.initial);}
 @override void dispose(){controller.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>AlertDialog(title:const Text('Edit nickname'),content:Form(key:form,child:TextFormField(controller:controller,validator:requiredText,maxLength:40)),actions:[
 TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Cancel')),FilledButton(onPressed:(){if(form.currentState!.validate())Navigator.pop(context,controller.text.trim());},child:const Text('Save'))]);
}
