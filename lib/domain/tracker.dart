import 'dart:convert';
import 'dart:math' as math;
import 'package:timezone/timezone.dart' as tz;
import 'catalog.dart';

String dateKey(DateTime date) => date.toIso8601String().substring(0,10);
String shift(String day,int delta)=>dateKey(DateTime.parse('${day}T00:00:00Z').add(Duration(days:delta)));
bool validDay(Object? v) => v is String && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v) && DateTime.tryParse(v)!=null && dateKey(DateTime.parse(v))==v;
bool validInt(Object? v,int max)=>v is int && v>=1 && v<=max;
bool validDate(Object? v)=>v is String && DateTime.tryParse(v)!=null;
String nowIso()=>DateTime.now().toUtc().toIso8601String();

class Daily {
  Daily(this.day,this.minutes,this.topics,this.goal,this.scheduled,this.progress);
  final String day;
  final int minutes,topics;
  final Json? goal;
  final bool scheduled;
  final double progress;
  bool get achieved=>progress>=1;
}
class Tracker {
  Tracker(this.catalog,this.data);
  final Catalog catalog;
  Json data;
  static String defaultZone = 'local';
  static Json fresh({String? day})=>{
    'completed':<String,String>{},'prior':<String,bool>{},'theme':'system','activePath':'physics-from-zero','customCourses':<String>[], 'lastStudied':<String,String>{},'resumeTopicId':null,'onboardingDone':false,
    'habits':{'timeZone':defaultZone,'goals':[{'effectiveFrom':day??dateKey(defaultZone=='local'?DateTime.now():tz.TZDateTime.now(tz.getLocation(defaultZone))),'mode':'time','minutes':60,'topics':3,'studyDays':[0,1,2,3,4,5,6]}], 'sessions':<Json>[], 'topicDays':<String,String>{}}
  };
  Json get completed=>data['completed'] as Json;
  Json get prior=>data['prior'] as Json;
  Json get habits=>data['habits'] as Json;
  Json get topicDays=>habits['topicDays'] as Json;
  List<Json> get goals=>objects(habits['goals']);
  List<Json> get sessions=>objects(habits['sessions']);
  String get today {
    final zone=habits['timeZone'] as String;
    return dateKey(zone=='local'?DateTime.now():tz.TZDateTime.now(tz.getLocation(zone)));
  }
  int count(Iterable<Topic> ts)=>ts.where((t)=>completed.containsKey(t.id)).length;
  int get totalDone=>count(catalog.byTopic.values);
  int get priorCount=>catalog.byTopic.keys.where((id)=>completed.containsKey(id)&&prior[id]==true).length;
  int get finishedCourses=>catalog.courses.where((c)=>c.topics.isNotEmpty&&count(c.topics)==c.topics.length).length;
  List<String> get pathIds {
    if(data['activePath']=='custom')return strings(data['customCourses']);
    for(final p in catalog.paths){if(p['id']==data['activePath'])return strings(p['courseIds']);}
    return <String>[];
  }
  Topic? get resume {
    final anchorId=data['resumeTopicId'];
    Topic? anchor=anchorId is String?catalog.byTopic[anchorId]:null;
    if(anchor==null){
      final done=catalog.byTopic.values.where((t)=>completed.containsKey(t.id)&&prior[t.id]!=true).toList()..sort((a,b)=>DateTime.parse(completed[b.id] as String).compareTo(DateTime.parse(completed[a.id] as String)));
      if(done.isNotEmpty)anchor=done.first;
    }
    if(anchor!=null){final list=catalog.byCourse[anchor.courseId]!.topics;final i=list.indexOf(anchor);for(final t in [...list.skip(i),...list.take(i)]){if(!completed.containsKey(t.id))return t;}}
    for(final id in pathIds){for(final t in catalog.byCourse[id]?.topics??<Topic>[]){if(!completed.containsKey(t.id))return t;}}
    return null;
  }
  void toggle(Topic t,bool asPrior){
    if(completed.containsKey(t.id)){completed.remove(t.id);prior.remove(t.id);topicDays.remove(t.id);}
    else {completed[t.id]=nowIso();if(asPrior){prior[t.id]=true;}else{prior.remove(t.id);topicDays[t.id]=today;(data['lastStudied'] as Json)[t.courseId]=nowIso();data['resumeTopicId']=t.id;}}
  }
  Json? goalAt(String day){final list=habits['goals'] as List<Object?>;int lo=0,hi=list.length;while(lo<hi){final mid=(lo+hi)~/2;final g=list[mid] as Json;if(str(g,'effectiveFrom').compareTo(day)<=0){lo=mid+1;}else{hi=mid;}}return lo==0?null:list[lo-1] as Json;}
  Map<String,List<int>> activityIndex(){final index=<String,List<int>>{};for(final s in sessions){(index.putIfAbsent(str(s,'day'),()=>[0,0]))[0]+=s['minutes'] as int;}for(final day in topicDays.values.cast<String>()){(index.putIfAbsent(day,()=>[0,0]))[1]++;}return index;}
  Daily daily(String day,Map<String,List<int>> index){final a=index[day]??[0,0];final g=goalAt(day);final scheduled=g!=null&&(g['studyDays'] as List<Object?>).contains(DateTime.parse(day).weekday-1);final time=g==null?0.0:math.min(1.0,a[0]/(g['minutes'] as int));final topics=g==null?0.0:math.min(1.0,a[1]/(g['topics'] as int));return Daily(day,a[0],a[1],g,scheduled,g?['mode']=='time'?time:g?['mode']=='topics'?topics:math.min(time,topics));}
  ({int current,int longest,int minutes,int active,int achieved,int topics,int review}) lifetime(){
    final index=activityIndex();final end=today;int current=0,longest=0,minutes=0,active=0,achieved=0,topics=0;
    for(var day=str(goals.first,'effectiveFrom');day.compareTo(end)<=0;day=shift(day,1)){final a=daily(day,index);minutes+=a.minutes;topics+=a.topics;if(a.minutes+a.topics>0)active++;if(a.scheduled){if(a.achieved){current++;achieved++;longest=math.max(longest,current);}else if(day!=end){current=0;}}}
    return (current:current,longest:longest,minutes:minutes,active:active,achieved:achieved,topics:topics,review:sessions.where((s)=>s['type']=='review'&&str(s,'day').compareTo(end)<=0).length);
  }
  void saveGoal(Json goal,{bool initial=false}){final day=initial?today:shift(today,1);habits['goals']=[...goals.where((g)=>str(g,'effectiveFrom').compareTo(day)<0),{...goal,'effectiveFrom':day}];}
  bool get canInitialGoal=>data['onboardingDone']!=true&&completed.isEmpty&&data['resumeTopicId']==null&&sessions.isEmpty&&topicDays.isEmpty&&goals.length==1&&goals.first['effectiveFrom']==today;
  String export()=>jsonEncode({'format':'physics-roadmap-backup','backupVersion':1,'storageVersion':1,'exportedAt':nowIso(),'data':data});
  static Json parse(String raw){
    if(utf8.encode(raw).length>5*1024*1024)throw const FormatException('Backup exceeds 5 MiB');
    final top=object(jsonDecode(raw));
    if(top.containsKey('format')&&(top['format']!='physics-roadmap-backup'||top['backupVersion']!=1||top['storageVersion']!=1||!validDate(top['exportedAt'])))throw const FormatException('Unsupported backup format');
    final d=top['format']==null?top:object(top['data']);
    if(d['schemaVersion']!=null&&d['schemaVersion']!=1)throw const FormatException('Unsupported storage version');
    final base=fresh();final result=<String,dynamic>{...base,...d};
    final done=object(result['completed']), prior=object(result['prior']),last=object(result['lastStudied']);
    if(!d.containsKey('completed')||!d.containsKey('theme')||!done.values.every(validDate)||!last.values.every(validDate)||!prior.values.every((v)=>v is bool)||!['light','dark','system'].contains(result['theme'])||result['activePath'] is! String||result['onboardingDone'] is! bool||(result['resumeTopicId']!=null&&result['resumeTopicId'] is! String))throw const FormatException('Invalid progress');
    result['customCourses']=strings(result['customCourses']).toSet().toList();result['completed']=done;result['prior']=prior;result['lastStudied']=last;result['onboardingDone']=d['onboardingDone']??true;
    final h=object(result['habits']);final zone=str(h,'timeZone');if(zone!='local')tz.getLocation(zone);final today=dateKey(zone=='local'?DateTime.now():tz.TZDateTime.now(tz.getLocation(zone)));final gs=objects(h['goals']);if(gs.isEmpty)throw const FormatException('Missing goals');
    String previous='1999-12-31';for(final g in gs){final day=str(g,'effectiveFrom');final days=List<int>.from(g['studyDays'] as List<Object?>);if(!validDay(day)||day.compareTo(previous)<=0||!['time','topics','both'].contains(g['mode'])||!validInt(g['minutes'],1440)||!validInt(g['topics'],10000)||days.isEmpty||days.toSet().length!=days.length||days.any((v)=>v<0||v>6))throw const FormatException('Invalid goals');previous=day;}
    final start=str(gs.first,'effectiveFrom');if(start.compareTo(today)>0)throw const FormatException('Future tracking start');
    bool activityDay(Object? day)=>day is String&&validDay(day)&&day.compareTo(start)>=0&&day.compareTo(today)<=0;
    final ss=objects(h['sessions']);final ids=<String>{};for(final s in ss){if(s['id'] is! String||str(s,'id').isEmpty||!ids.add(str(s,'id'))||!activityDay(s['day'])||s['courseId'] is! String||!validInt(s['minutes'],1440)||!['learning','review'].contains(s['type'])||!validDate(s['createdAt']))throw const FormatException('Invalid session');}
    final td=object(h['topicDays']);if(td.entries.any((e)=>!done.containsKey(e.key)||prior[e.key]==true||!activityDay(e.value)))throw const FormatException('Invalid topic history');
    result['habits']={...h,'goals':gs,'sessions':ss,'topicDays':td};return result;
  }
}
