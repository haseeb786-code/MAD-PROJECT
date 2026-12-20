import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/store.dart';
import '../data/review.dart';

class ReviewTile extends StatelessWidget{
  const ReviewTile({super.key});
  @override Widget build(BuildContext context){
    final s=context.watch<CareState>();
    if(s.role==CareRole.caretaker) return const SizedBox.shrink();
    return Card(margin:const EdgeInsets.only(bottom:14),child:ListTile(
      leading:const Icon(Icons.assignment_outlined,color:Color(0xff276056)),
      title:const Text('Case review',style:TextStyle(fontWeight:FontWeight.bold)),
      subtitle:Text(s.review?.next??'No shared intake'),
      trailing:const Icon(Icons.chevron_right),
      onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const ReviewPage()))));
  }
}

class ReviewPage extends StatefulWidget{
  const ReviewPage({super.key});
  @override State<ReviewPage> createState()=>_ReviewPageState();
}
class _ReviewPageState extends State<ReviewPage>{
  final field=TextEditingController();
  bool permission=false;
  String? error;
  @override void dispose(){field.dispose();super.dispose();}
  Future<void> send(ReviewAction action)async{
    final state=context.read<CareState>();
    if(state.busy)return;
    if(action==ReviewAction.withdraw||action==ReviewAction.reset){
      final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
        title:const Text('Clear this review?'),
        content:const Text('This removes the review, shared snapshot and follow-up. Daily records and practice history stay on this device.'),
        actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
          FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Clear review'))]));
      if(!mounted||yes!=true)return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      await state.reviewAction(action,text:field.text,permission:permission);
      if(mounted)setState((){field.clear();permission=false;error=null;});
    }on ArgumentError{
      if(mounted)setState(()=>error='Enter at least three characters.');
    }catch(_){if(mounted)setState(()=>error='Unable to save. Check this step and try again.');}
  }
  Widget item(String label,String value)=>Card(child:ListTile(
    title:Text(label,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(value)));
  @override Widget build(BuildContext context){
    final s=context.watch<CareState>();
    final r=s.review;
    if(r==null){return Scaffold(appBar:AppBar(title:const Text('Case review')),
      body:const Center(child:Text('No intake shared with this profile.')));}
    final parent=s.role==CareRole.parent;
    final intake=parent&&r.step==ReviewStep.intake;
    final assess=s.role==CareRole.therapist&&r.step==ReviewStep.assessment;
    final decide=s.role==CareRole.physician&&r.step==ReviewStep.decision;
    Widget button(String name,ReviewAction a)=>FilledButton(onPressed:s.busy||(a==ReviewAction.send&&!permission)?null:()=>send(a),child:Text(name));
    return Scaffold(appBar:AppBar(title:const Text('Case review')),
      body:SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(16),
       child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:600),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          const Text('CASE 01     •     SAM     •     FICTIONAL',style:TextStyle(color:Color(0xff15584f),fontWeight:FontWeight.bold)),
          Text(r.next,style:Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height:10),
          LinearProgressIndicator(value:(r.step.index+1)/5,minHeight:6),
          const SizedBox(height:10),
          if(intake) ...[
            item('Snapshot to share',s.summary),
            CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Allow review'),
              subtitle:const Text('Share this fictional intake and snapshot with the demo therapist and physician.'),
              value:permission,onChanged:(v)=>setState(()=>permission=v??false))
          ]else ...[
            item('Family intake',r.intake),item('Snapshot at submission',r.evidence),
            if(r.assessment.isNotEmpty)item('Assessment v${r.version}',r.assessment),
            if(r.request.isNotEmpty)item('More detail requested',r.request),
            if(r.family.isNotEmpty)...[
              item('Released family summary',r.family),
              item('Follow-up',r.followUp),
              if(parent&&r.step==ReviewStep.released)button('Confirm follow-up',ReviewAction.confirm)
            ]
          ],
          if(intake||assess||decide)...[
            const SizedBox(height:10),
            TextField(controller:field,maxLength:300,maxLines:3,decoration:InputDecoration(
             alignLabelWithHint:true,labelText:intake?'Home observation':assess?'Assessment notes':'Family summary or revision request')),
          ],
          if(error!=null)Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
          if(intake)button('Submit intake',ReviewAction.send),
          if(assess)button('Submit assessment',ReviewAction.assess),
          if(decide)...[button('Release to family',ReviewAction.release),
            OutlinedButton(onPressed:s.busy?null:()=>send(ReviewAction.revise),child:const Text('Request more detail'))],
          if(parent&&!intake)TextButton(onPressed:s.busy?null:()=>send(r.step==ReviewStep.confirmed?ReviewAction.reset:ReviewAction.withdraw),
            child:Text(r.step==ReviewStep.confirmed?'Clear and start again':'Withdraw permission')),
          const Text('Classroom simulation only. No diagnosis or medical advice.',textAlign:TextAlign.center),
        ]))))));
  }
}
