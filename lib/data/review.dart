enum ReviewStep { intake, assessment, decision, released, confirmed }
enum ReviewAction { send, withdraw, assess, revise, release, confirm, reset }

/// A single teaching case. This permission only covers this review.
class Review {
  final ReviewStep step;
  final String intake, evidence, assessment, request, family, followUp;
  final int version;
  const Review({this.step=ReviewStep.intake,this.intake='',this.evidence='',
    this.assessment='',this.request='',this.family='',this.followUp='',this.version=0});

  String get next=>['Parent intake','Therapist assessment','Physician review',
    'Family response','Follow-up confirmed'][step.index];

  Map<String,dynamic> toMap()=>{'step':step.name,'intake':intake,'evidence':evidence,
    'assessment':assessment,'request':request,'family':family,'followUp':followUp,'version':version};
  factory Review.fromMap(Map<String,dynamic> m)=>Review(step:ReviewStep.values.byName(m['step']),
    intake:m['intake'],evidence:m['evidence'],assessment:m['assessment'],request:m['request'],
    family:m['family'],followUp:m['followUp'],version:m['version']);
  Review apply(String actor, ReviewAction action, {String text='',bool permission=false,
    String snapshot='',DateTime? now}){
    final value=text.trim();
    void require(String who,ReviewStep expected,{bool note=true}){
      if(actor!=who||step!=expected) throw StateError('Incorrect handoff');
      if(note&&(value.length<3||value.length>300)) throw ArgumentError('Enter 3 to 300 characters');
    }
    Review changed(Map<String,dynamic> patch)=>Review.fromMap({...toMap(),...patch});
    switch(action){
      case ReviewAction.send:
        require('parent',ReviewStep.intake);
        if(!permission) throw StateError('Permission required');
        return Review(step:ReviewStep.assessment,intake:value,evidence:snapshot);
      case ReviewAction.withdraw:
        if(actor!='parent'||step==ReviewStep.intake) throw StateError('No active permission');
        return const Review();
      case ReviewAction.assess:
        require('therapist',ReviewStep.assessment);
        return changed({'step':'decision','assessment':value,'version':version+1,'request':''});
      case ReviewAction.revise:
        require('physician',ReviewStep.decision);
        return changed({'step':'assessment','request':value});
      case ReviewAction.release:
        require('physician',ReviewStep.decision);
        final d=now??DateTime.now();
        final date=DateTime(d.year,d.month,d.day+7).toIso8601String().substring(0,10);
        return changed({'step':'released','family':value,'followUp':date});
      case ReviewAction.confirm:
        require('parent',ReviewStep.released,note:false);
        return changed({'step':'confirmed'});
      case ReviewAction.reset:
        require('parent',ReviewStep.confirmed,note:false);
        return const Review();
    }
  }
}
