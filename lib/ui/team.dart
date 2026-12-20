import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/round.dart';
import '../data/store.dart';

const pine=Color(0xff15584f);
const mint=Color(0xffdef3ea);

class Login extends StatefulWidget {
  const Login({super.key});
  @override State<Login> createState()=>_LoginState();
}
class _LoginState extends State<Login>{
  CareRole role=CareRole.parent;
  final password=TextEditingController();
  bool hidden=true;
  String? error;
  @override void dispose(){password.dispose();super.dispose();}
  Future<void> submit() async {
    final state=context.read<CareState>();
    if(state.busy) return;
    if(password.text.isEmpty){setState(()=>error='Enter your password');return;}
    FocusScope.of(context).unfocus();
    setState(()=>error=null);
    try {
      final ok=await state.signIn(role,password.text);
      if(!ok && mounted){
        password.clear();
        setState(()=>error='Incorrect password for this profile');
      }
    } catch(_){if(mounted)setState(()=>error='Unable to sign in. Please retry.');}
  }
  @override Widget build(BuildContext context){
    final state=context.watch<CareState>();
    return Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(
      padding:const EdgeInsets.all(22),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),
      child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        const Row(children:[Icon(Icons.favorite_outline,color:pine),SizedBox(width:8),Text('Care Companion',style:TextStyle(fontWeight:FontWeight.bold,color:pine))]),
        const SizedBox(height:20),
        Text('Welcome back',style:Theme.of(context).textTheme.headlineMedium?.copyWith(color:pine,fontWeight:FontWeight.bold)),
        const Text('Choose a profile and enter your password.'),
        const SizedBox(height:16),
        for(final pair in [[CareRole.parent,CareRole.caretaker],[CareRole.therapist,CareRole.physician]])
          Row(children:[for(final item in pair) Expanded(child:Padding(padding:const EdgeInsets.all(3),
            child:Material(color:item==role?pine:mint,borderRadius:BorderRadius.circular(18),
              child:Semantics(selected:item==role,button:true,child:InkWell(
                borderRadius:BorderRadius.circular(18),
                onTap:state.busy?null:()=>setState((){role=item;password.clear();error=null;hidden=true;}),
                child:Padding(padding:const EdgeInsets.all(13),child:DefaultTextStyle(
                 style:TextStyle(color:item==role?Colors.white:pine,fontSize:14),
                 child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                   Icon([Icons.family_restroom,Icons.volunteer_activism_outlined,Icons.medical_services_outlined,Icons.extension_outlined][item.index],
                     color:item==role?Colors.white:pine),
                   const SizedBox(height:5),Text(item.label,style:const TextStyle(fontWeight:FontWeight.bold)),
                   Text(state.names[item]??item.nickname,maxLines:1,overflow:TextOverflow.ellipsis)
                 ]))))))))]),
        const SizedBox(height:15),
        TextField(controller:password,obscureText:hidden,enabled:!state.busy,
          enableSuggestions:false,autocorrect:false,onSubmitted:(_)=>submit(),
          decoration:InputDecoration(labelText:'Password',errorText:error,
            prefixIcon:const Icon(Icons.lock_outline),suffixIcon:IconButton(
              tooltip:hidden?'Show password':'Hide password',onPressed:()=>setState(()=>hidden=!hidden),
              icon:Icon(hidden?Icons.visibility_outlined:Icons.visibility_off_outlined)))),
        const SizedBox(height:12),
        FilledButton(onPressed:state.busy?null:submit,child:Text(state.busy?'Checking…':'Sign in')),
        const SizedBox(height:10),const Text('Local classroom demo • Fictional records only',textAlign:TextAlign.center,style:TextStyle(fontSize:12))
      ]))))));
  }
}

class TeamTile extends StatelessWidget {
  const TeamTile({super.key});
  @override Widget build(BuildContext context){
    final s=context.watch<CareState>();
    final c=s.current;
    final mine=c.stage.owner==s.role.label;
    return Card(color:mint,margin:const EdgeInsets.symmetric(vertical:12),child:ListTile(
      leading:const Icon(Icons.groups_outlined,color:pine),
      title:const Text('Team practice',style:TextStyle(color:pine,fontWeight:FontWeight.bold)),
      subtitle:Text(mine?'Your turn · ${c.stage.action}':'Next · ${c.stage.owner}'),
      trailing:const Icon(Icons.chevron_right),
      onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const TeamPage()))));
  }
}

class TeamPage extends StatelessWidget{
  const TeamPage({super.key});
  @override Widget build(BuildContext context){
    final s=context.watch<CareState>();
    final c=s.current;
    final mine=c.stage.owner==s.role.label;
    final past=s.history;
    final independent=past.fold<int>(0,(n,p)=>n+p.independent);
    final total=past.fold<int>(0,(n,p)=>n+p.trials);
    return Scaffold(appBar:AppBar(title:const Text('Team practice')),
      body:SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(18),
       child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:620),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:pine,borderRadius:BorderRadius.circular(22)),
            child:DefaultTextStyle(style:const TextStyle(color:Colors.white,fontSize:15),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('STEP ${c.stage.index+1} / 6     •     ${c.stage.owner.toUpperCase()}'),
              const SizedBox(height:8),Text(c.goal.isEmpty?'A shared goal':c.goal,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
              if(c.goal.isNotEmpty)Text('Target · ${c.target} independent attempts'),
              const SizedBox(height:14),LinearProgressIndicator(value:(c.stage.index+1)/6,color:mint,backgroundColor:Colors.white24,minHeight:5)
            ]))),
          if(c.method.isNotEmpty)ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.extension_outlined),title:Text(c.method),subtitle:Text('Therapist plan · ${c.trials} attempts')),
          if(c.stage.index>=Stage.review.index)ResultCard(c),
          if(mine) ActionPanel(key:ValueKey(c.stage)) else ...[
            const SizedBox(height:12),
            Card(child:ListTile(title:Text('Next up · ${c.stage.owner}'),subtitle:Text(c.stage.action),
              leading:const Icon(Icons.forward_to_inbox_outlined))),
            FilledButton.icon(icon:const Icon(Icons.switch_account_outlined),label:const Text('Switch profile'),
              onPressed:s.busy?null:() {Navigator.pop(context);s.signOut();})
          ],
          if(c.timeline.isNotEmpty)ExpansionTile(title:const Text('Activity timeline'),
            children:[for(final line in c.timeline.reversed)ListTile(title:Text(line))]),
          const SizedBox(height:18),
          Text('Completed sessions · ${past.length}',style:Theme.of(context).textTheme.titleMedium),
          if(past.isEmpty)const Text('Acknowledge feedback to save a session here.')
          else ...[
            Text('${(100*independent/total).round()}% independent across $total attempts'),
            for(final p in past) Card(child:ExpansionTile(title:Text(p.goal),subtitle:Text('${p.percent}% independent · ${p.reached?"Target reached":"Below target"}'),
              children:[ListTile(title:Text(p.method)),ResultCard(p),for(final line in p.timeline)ListTile(title:Text(line))]))
          ]
        ]))))));
  }
}

class ResultCard extends StatelessWidget{
  final Practice item;
  const ResultCard(this.item,{super.key});
  @override Widget build(BuildContext context){
    final c=item;
    return Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('${c.percent}% independent',style:Theme.of(context).textTheme.titleLarge),
      Text('${c.reached?"Target reached":"Below target"} · ${c.seconds}s elapsed'),
      for(final o in Outcome.values)...[
        const SizedBox(height:8),Text('${o.name} · ${c.count(o)} / ${c.trials}'),
        LinearProgressIndicator(value:c.count(o)/c.trials,color:[pine,Colors.indigo,Colors.orange][o.index],minHeight:6)],
      const SizedBox(height:12),Text('Caretaker · ${c.note}'),
      if(c.feedback.isNotEmpty)Container(margin:const EdgeInsets.only(top:10),padding:const EdgeInsets.all(12),color:mint,child:Text('Physician · ${c.feedback}'))
    ])));
  }
}

class ActionPanel extends StatefulWidget {
  const ActionPanel({super.key});
  @override State<ActionPanel> createState()=>_ActionPanelState();
}
class _ActionPanelState extends State<ActionPanel>{
  final field=TextEditingController();
  int number=3;
  String? error;
  @override void initState(){
    super.initState();
    final c=context.read<CareState>().current;
    if(c.stage==Stage.design)number=c.target+1;
  }
  @override void dispose(){field.dispose();super.dispose();}
  Future<void> submit({Outcome? outcome,bool undo=false})async{
    final s=context.read<CareState>();
    if(s.busy)return;
    if(outcome==null&&!undo&&s.current.stage!=Stage.ready&&s.current.stage!=Stage.feedback&&field.text.trim().length<3){
      setState(()=>error='Enter at least three characters');return;
    }
    FocusScope.of(context).unfocus();
    try{
      await s.advance(text:field.text,number:number,result:outcome,undo:undo);
    }catch(_){if(mounted)setState(()=>error='Could not save this step. Please retry.');}
  }
  @override Widget build(BuildContext context){
    final s=context.watch<CareState>();
    final c=s.current;
    final stage=c.stage;
    final planning=stage==Stage.design||stage==Stage.request;
    final running=stage==Stage.running;
    final finished=c.outcomes.length==c.trials;
    final min=stage==Stage.request?1:c.target;
    final max=stage==Stage.request?8:10;
    final label=['Practice goal','Practice instructions','','Observation','Review note',''][stage.index];
    final hint=['Take turns during a game','Pass the ball back and forth','','Waited between turns','Which activities were easiest?',''][stage.index];
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const SizedBox(height:12),Text(c.stage.action,style:Theme.of(context).textTheme.titleLarge),
      if(planning)Row(children:[
        Expanded(child:Text(stage==Stage.request?'Independent target':'Total attempts')),
        IconButton(tooltip:'Decrease',onPressed:number<=min?null:()=>setState(()=>number--),icon:const Icon(Icons.remove_circle_outline)),
        Text('$number'),IconButton(tooltip:'Increase',onPressed:number>=max?null:()=>setState(()=>number++),icon:const Icon(Icons.add_circle_outline))
      ]),
      if(stage==Stage.ready)const Text('Record one result per attempt. The timer continues if you leave.'),
      if(running)...[
        Elapsed(c.start),
        Text('${c.outcomes.length} of ${c.trials} attempts · ${c.independent} independent'),
        const SizedBox(height:8),LinearProgressIndicator(value:c.outcomes.length/c.trials,minHeight:8),
        if(!finished) for(final o in Outcome.values)
          FilledButton.tonal(onPressed:s.busy?null:()=>submit(outcome:o),child:Text(['Independent','Supported','Skipped'][o.index])),
        if(c.outcomes.isNotEmpty)TextButton(onPressed:s.busy?null:()=>submit(undo:true),child:const Text('Undo last attempt'))
      ],
      if(label.isNotEmpty&&(!running||finished))...[
        const SizedBox(height:10),
        TextField(controller:field,maxLength:[80,160,1,200,240,1][stage.index],maxLines:2,
          decoration:InputDecoration(labelText:label,hintText:hint,alignLabelWithHint:true)),
      ],
      if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
      if(!running||finished) FilledButton(onPressed:s.busy?null:()=>submit(),child:Text([
        'Send to therapist','Assign to caretaker','Start timer','Send for review','Send feedback','Acknowledge and finish'
      ][stage.index]))
    ]);
  }
}

class Elapsed extends StatefulWidget {
  final int start;
  const Elapsed(this.start,{super.key});
  @override State<Elapsed> createState()=>_ElapsedState();
}
class _ElapsedState extends State<Elapsed>{
  late final Timer timer;
  @override void initState(){super.initState();timer=Timer.periodic(const Duration(seconds:1),(_)=>setState((){}));}
  @override void dispose(){timer.cancel();super.dispose();}
  @override Widget build(BuildContext context){
    final seconds=((DateTime.now().millisecondsSinceEpoch-widget.start)~/1000).clamp(0,99999999);
    return Text('${seconds~/60}:${(seconds%60).toString().padLeft(2,"0")} elapsed',style:Theme.of(context).textTheme.titleMedium);
  }
}
