import 'review.dart';
import 'dart:convert';
import 'access.dart';
import 'round.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

String dayKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

class Activity {
  final int? id;
  final String title, kind, date, time, note;
  final bool done;
  const Activity({this.id, required this.title, required this.kind,
    required this.date, this.time = '09:00', this.note = '', this.done = false});
  factory Activity.fromMap(Map<String, Object?> m) => Activity(
    id: m['id'] as int, title: m['title'] as String, kind: m['kind'] as String,
    date: m['date'] as String, time: m['time'] as String,
    note: m['note'] as String, done: m['done'] == 1);
  Map<String, Object?> toMap() => {'title':title,'kind':kind,'date':date,
    'time':time,'note':note,'done':done ? 1 : 0};
  Activity withDone(bool value) => Activity(id:id,title:title,kind:kind,
    date:date,time:time,note:note,done:value);
}

class Observation {
  final int? id;
  final String date, context, mood, note;
  const Observation({this.id,required this.date,required this.context,
    required this.mood,required this.note});
  factory Observation.fromMap(Map<String,Object?> m) => Observation(
    id:m['id'] as int,date:m['date'] as String,context:m['context'] as String,
    mood:m['mood'] as String,note:m['note'] as String);
  Map<String,Object?> toMap()=>{'date':date,'context':context,'mood':mood,'note':note};
}

abstract class CareRepository {
  Future<List<Activity>> activities();
  Future<List<Observation>> observations();
  Future<String?> getSetting(String key);
  Future<void> setSetting(String key,String value);
  Future<int> saveActivity(Activity item);
  Future<void> removeActivity(int id);
  Future<void> saveObservation(Observation item);
  Future<void> removeObservation(int id);
}

class SqliteCareRepository implements CareRepository {
  Database? _db;
  Future<Database> get db async => _db ??= await openDatabase(
    p.join(await getDatabasesPath(),'care_companion.db'),version:1,
    onCreate:(db,version) async {
      await db.execute('CREATE TABLE activities (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, kind TEXT NOT NULL, date TEXT NOT NULL, time TEXT NOT NULL, note TEXT NOT NULL, done INTEGER NOT NULL)');
      await db.execute('CREATE TABLE observations (id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, context TEXT NOT NULL, mood TEXT NOT NULL, note TEXT NOT NULL)');
      await db.execute('CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
    });
  @override Future<List<Activity>> activities() async =>
    (await (await db).query('activities',orderBy:'date DESC, time ASC')).map(Activity.fromMap).toList();
  @override Future<List<Observation>> observations() async =>
    (await (await db).query('observations',orderBy:'date DESC, id DESC')).map(Observation.fromMap).toList();
  @override Future<String?> getSetting(String key) async {
    final rows=await (await db).query('settings',where:'key = ?',whereArgs:[key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }
  @override Future<void> setSetting(String key,String value) async {
    await (await db).insert('settings',{'key':key,'value':value},conflictAlgorithm:ConflictAlgorithm.replace);
  }
  @override Future<int> saveActivity(Activity item) async {
    final d=await db;
    if(item.id==null) return d.insert('activities',item.toMap());
    await d.update('activities',item.toMap(),where:'id = ?',whereArgs:[item.id]);
    return item.id!;
  }
  @override Future<void> removeActivity(int id) async {
    await (await db).delete('activities',where:'id = ?',whereArgs:[id]);
  }
  @override Future<void> saveObservation(Observation item) async {
    final d=await db;
    if(item.id==null) {await d.insert('observations',item.toMap());}
    else {await d.update('observations',item.toMap(),where:'id = ?',whereArgs:[item.id]);}
  }
  @override Future<void> removeObservation(int id) async {
    await (await db).delete('observations',where:'id = ?',whereArgs:[id]);
  }
}

enum CareRole {
  parent('Parent', 'Amina', 'Organize the daily plan'),
  caretaker('Caretaker', 'Bilal', 'Check off tasks and log observations'),
  physician('Physician', 'Dr. Noor', 'Review the journal and progress'),
  therapist('Therapist', 'Sara', 'Plan and track therapy sessions');

  const CareRole(this.label, this.nickname, this.summary);
  final String label, nickname, summary;
  bool get canPlan => this == parent || this == therapist;
  bool get canLog => this != physician;
  bool manages(String kind) => this == parent || (this == therapist && kind == 'Therapy');
  bool canCheck(String kind) => manages(kind) || this == caretaker;
}

class CareState extends ChangeNotifier {
  final CareRepository repository;
  CareState(this.repository);
  List<Activity> activities=[];
  List<Observation> observations=[];
  String profile='';
  CareRole role = CareRole.parent;
  final names = <CareRole,String>{};

  Review _review=const Review();
  Review? get review {
    if(profile.isEmpty||role==CareRole.caretaker) return null;
    if(role!=CareRole.parent) return _review.step==ReviewStep.intake?null:_review;
    // Only released summaries are visible to the family, never staff drafts.
    return Review.fromMap({..._review.toMap(),'assessment':'','request':''});
  }

  Future<void> reviewAction(ReviewAction action,{String text='',bool permission=false}) =>
    _change(() async {
      if(profile.isEmpty) throw StateError('Sign in');
      final updated=_review.apply(role.name,action,text:text,permission:permission,snapshot:summary);
      await repository.setSetting('review.v1',jsonEncode(updated.toMap()));
      _review=updated;
    });

  String get summary {
    final now=DateTime.now();
    final days=List.generate(7,(i)=>dayKey(DateTime(now.year,now.month,now.day-i)));
    final records=activities.where((a)=>days.contains(a.date)).toList();
    final count=observations.where((o)=>days.contains(o.date)).length;
    final practice=history.isEmpty?'No archived practice':'Last practice: ${history.first.percent}% independent';
    return '7 days · ${records.where((a)=>a.done).length}/${records.length} activities complete · $count journal entries. $practice.';
  }
  Practice current = const Practice();
  List<Practice> history = [];
  Future<bool> signIn(CareRole selected, String password) => _change(() async {
    if (profile.isNotEmpty || !await verifyDemo(selected.name,password)) return false;
    role = selected;
    profile = names[selected] ?? selected.nickname;
    return true;
  });
  Future<void> signOut() => _change(() async {profile='';});

  // Each transition and the history it creates share one atomic SQLite write.
  Future<void> advance({String text='', int number=0, Outcome? result, bool undo=false}) =>
      _change(() async {
    final c=current;
    if(profile.isEmpty || c.stage.owner!=role.label) throw StateError('Wrong role');
    final value=text.trim();
    final now=DateTime.now();
    final stamp=now.toIso8601String().substring(0,16).replaceFirst('T',' ');
    final event='$stamp · ${role.label} · ${c.stage.action}';
    final events=[...c.timeline,event];
    var archive=history;
    var next=c.update({'timeline':events});
    switch(c.stage){
      case Stage.request:
        if(value.length<3||value.length>80||number<1||number>8) throw ArgumentError();
        next=next.update({'goal':value,'target':number,'stage':'design'});
      case Stage.design:
        if(value.length<3||value.length>160||number<c.target||number>10) throw ArgumentError();
        next=next.update({'method':value,'trials':number,'stage':'ready'});
      case Stage.ready:
        next=next.update({'stage':'running','start':now.millisecondsSinceEpoch});
      case Stage.running:
        final answers=[...c.outcomes];
        if(undo && answers.isNotEmpty){
          answers.removeLast();
          next=c.update({'outcomes':answers});
        }else if(result!=null && answers.length<c.trials){
          answers.add(result.name);
          next=c.update({'outcomes':answers});
        }else if(result==null && !undo && answers.length==c.trials && value.length>=3 && value.length<=200){
          final elapsed=now.difference(DateTime.fromMillisecondsSinceEpoch(c.start)).inSeconds;
          next=next.update({'note':value,'seconds':elapsed<0?0:elapsed,'stage':'review'});
        }else{throw StateError('Finish all attempts and add an observation');}
      case Stage.review:
        if(value.length<3||value.length>240) throw ArgumentError();
        next=next.update({'feedback':value,'stage':'feedback'});
      case Stage.feedback:
        archive=[next,...history];
        next=const Practice();
    }
    await repository.setSetting('practice.v2',jsonEncode({'active':next.toMap(),
      'history':archive.map((p)=>p.toMap()).toList()}));
    current=next;
    history=archive;
  });
  bool loading=true, busy=false;
  String? error;
  Future<void> initialize() async {
    loading=true; error=null; notifyListeners();
    try {
      for (final item in CareRole.values) {
        names[item] = await repository.getSetting('name.${item.name}') ?? item.nickname;
      }

      profile='';
      final reviewJson=await repository.getSetting('review.v1');
      _review=reviewJson==null?const Review():Review.fromMap(jsonDecode(reviewJson));
      final saved=await repository.getSetting('practice.v2');
      if(saved!=null){
        final data=jsonDecode(saved) as Map<String,dynamic>;
        current=Practice.fromMap(data['active']);
        history=[for(final item in data['history']) Practice.fromMap(item)];
      }
      await _reload();
    } catch(e) {error='Could not open saved records. Please retry.';}
    finally {loading=false;notifyListeners();}
  }
  Future<void> _reload() async {
    activities=await repository.activities();
    observations=await repository.observations();
  }
  Future<T> _change<T>(Future<T> Function() action) async {
    if(busy) throw StateError('Another change is in progress.');
    busy=true;notifyListeners();
    try {final result=await action();await _reload();return result;}
    finally {busy=false;notifyListeners();}
  }
  Future<void> setProfile(String value) => _change(() async {
    if(profile.isEmpty||value.trim().isEmpty) throw StateError('Sign in');
    await repository.setSetting('name.${role.name}',value);names[role]=value;profile=value;
  });
  Future<int> saveActivity(Activity item) => _change(() async {
    if(profile.isEmpty) throw StateError('Sign in');
    if(item.id!=null){
      final old=activities.firstWhere((a)=>a.id==item.id);
      if(!role.manages(old.kind)){
        if(!role.canCheck(old.kind)||!mapEquals(old.withDone(item.done).toMap(),item.toMap())){
          throw StateError('Cannot edit this activity');
        }
        return repository.saveActivity(item);
      }
    }
    if(!role.manages(item.kind)) throw StateError('Cannot plan');
    return repository.saveActivity(item);
  });
  Future<void> deleteActivity(int id)=>_change(() async {if(profile.isEmpty||!role.manages(activities.firstWhere((a)=>a.id==id).kind)) throw StateError('Cannot delete');await repository.removeActivity(id);});
  Future<void> saveObservation(Observation item)=>_change(() async {if(profile.isEmpty||!role.canLog||(item.id!=null&&role!=CareRole.parent)) throw StateError('Cannot edit');await repository.saveObservation(item);});
  Future<void> deleteObservation(int id)=>_change(() async {if(profile.isEmpty||role!=CareRole.parent) throw StateError('Cannot delete');await repository.removeObservation(id);});
  List<Activity> forDay(DateTime date)=>activities.where((a)=>a.date==dayKey(date)).toList();
  double completion(DateTime date) {
    final all=forDay(date);
    return all.isEmpty?0:all.where((a)=>a.done).length/all.length;
  }
  Future<void> addDemo() => _change(() async {
    if(profile.isEmpty||role!=CareRole.parent) throw StateError("Parent only");
    final today=dayKey(DateTime.now());
    if(activities.any((a)=>a.date==today)) return;
    for(final a in [
      Activity(title:'Morning routine',kind:'Routine',date:today,time:'08:00'),
      Activity(title:'Reading together',kind:'Routine',date:today,time:'10:00',done:true),
      Activity(title:'Communication practice',kind:'Therapy',date:today,time:'15:00'),
    ]) {await repository.saveActivity(a);}
    await repository.saveObservation(Observation(date:today,context:'Reading together',mood:'Calm',note:'Example observation for demonstration.'));
  });
}
