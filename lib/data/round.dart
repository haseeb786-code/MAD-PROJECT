enum Stage {
  request('Set a goal','Parent'),
  design('Design session','Therapist'),
  ready('Start practice','Caretaker'),
  running('Record attempts','Caretaker'),
  review('Review results','Physician'),
  feedback('Read feedback','Parent');
  const Stage(this.action,this.owner);
  final String action,owner;
}

enum Outcome { independent, supported, skipped }

class Practice {
  final String goal, method, note, feedback;
  final int target, trials;
  final List<String> outcomes, timeline;
  final int start, seconds;
  final Stage stage;
  const Practice({this.goal='',this.method='',this.note='',this.feedback='',
    this.target=3,this.trials=5,this.outcomes=const [],this.timeline=const [],
    this.start=0,this.seconds=0,this.stage=Stage.request});
  int count(Outcome value)=>outcomes.where((x)=>x==value.name).length;
  int get independent=>count(Outcome.independent);
  int get percent=>outcomes.isEmpty?0:(100*independent/outcomes.length).round();
  bool get reached=>independent>=target;

  Map<String,dynamic> toMap()=>{'goal':goal,'method':method,'note':note,
    'feedback':feedback,'target':target,'trials':trials,'outcomes':outcomes,
    'timeline':timeline,'start':start,'seconds':seconds,'stage':stage.name};
  factory Practice.fromMap(Map<String,dynamic> data)=>Practice(
    goal:data['goal'],method:data['method'],note:data['note'],feedback:data['feedback'],
    target:data['target'],trials:data['trials'],start:data['start'],seconds:data['seconds'],
    stage:Stage.values.byName(data['stage']),
    outcomes:List<String>.from(data['outcomes']),timeline:List<String>.from(data['timeline']));
  Practice update(Map<String,dynamic> values)=>Practice.fromMap({...toMap(),...values});
}
