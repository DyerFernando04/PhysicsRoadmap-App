import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_roadmap/app/app.dart';
import 'package:physics_roadmap/domain/catalog.dart';
import 'package:physics_roadmap/domain/tracker.dart';
import 'package:timezone/data/latest_all.dart' as tz;

Tracker fresh() => Tracker(Catalog(object(jsonDecode(File('assets/curriculum.json').readAsStringSync()))),Tracker.fresh());
void main() {
  setUpAll(tz.initializeTimeZones);
  testWidgets('desktop shell navigates to full curriculum and changes theme', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200,800));
    addTearDown(()=>tester.binding.setSurfaceSize(null));
    final t=fresh();
    await tester.pumpWidget(PhysicsRoadmapApp(initialTracker:t));
    await tester.pumpAndSettle();
    expect(find.text('Your learning journey'),findsOneWidget);
    expect(find.byType(NavigationRail),findsOneWidget);
    await tester.tap(find.text('Explore curriculum'));
    await tester.pumpAndSettle();
    expect(find.text('00 · Pre-University Foundations'),findsOneWidget);
    await tester.tap(find.text('Arithmetic and Algebra'));
    await tester.pumpAndSettle();
    expect(find.text('Course progress'),findsOneWidget);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,ThemeMode.dark);
    expect(t.data['theme'],'dark');
    expect(tester.takeException(),isNull);
  });
  testWidgets('mobile navigation and more menu at 360 pixels', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360,740));
    addTearDown(()=>tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(PhysicsRoadmapApp(initialTracker:fresh()));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar),findsOneWidget);
    expect(find.byType(NavigationRail),findsNothing);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    expect(find.text('Physics Roadmap · v0.1.0'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
  test('catalog integrity and paths',(){final t=fresh();expect(t.catalog.courses.length,56);expect(t.catalog.byTopic.length,2679);expect(t.catalog.paths.length,4);for(final p in t.catalog.paths){expect(strings(p['courseIds']).every(t.catalog.byCourse.containsKey),isTrue);}});
  test('prior knowledge does not count toward daily goals and undo removes activity',(){final t=fresh(),topic=t.catalog.byCourse['FND-01']!.topics.first;t.toggle(topic,true);expect(t.totalDone,1);expect(t.priorCount,1);expect(t.topicDays,isEmpty);t.toggle(topic,false);t.toggle(topic,false);expect(t.topicDays[topic.id],t.today);expect(t.resume?.id,isNot(topic.id));t.toggle(topic,false);expect(t.totalDone,0);expect(t.topicDays,isEmpty);});
  test('goal changes preserve history; initial setup applies today',(){final t=fresh();final goal=<String,dynamic>{'mode':'topics','minutes':60,'topics':1,'studyDays':[0,1,2,3,4,5,6]};expect(t.canInitialGoal,isTrue);t.saveGoal(goal,initial:true);expect(t.goalAt(t.today)?['mode'],'topics');t.saveGoal({...goal,'topics':2});expect(t.goalAt(t.today)?['topics'],1);expect(t.goalAt(shift(t.today,1))?['topics'],2);});
  test('backup round trip preserves progress and rejects corrupt activity',(){final t=fresh();final topic=t.catalog.byCourse['FND-01']!.topics.first;t.toggle(topic,false);final raw=t.export();final d=Tracker.parse(raw);expect(d['completed'],t.completed);expect(object(d['habits'])['topicDays'],t.topicDays);expect(()=>Tracker.parse('{}'),throwsFormatException);t.topicDays['missing']='2000-01-01';expect(()=>Tracker.parse(t.export()),throwsFormatException);});
  test('rest days do not extend or break streak; unfinished today is not a failed day',(){final t=fresh();final today=t.today;final start=shift(today,-3);final a=DateTime.parse(start).weekday-1;final b=DateTime.parse(shift(today,-1)).weekday-1;final c=DateTime.parse(today).weekday-1;t.habits['goals']=[{'effectiveFrom':start,'mode':'time','minutes':30,'topics':1,'studyDays':[a,b,c]}];t.habits['sessions']=[for(final d in [start,shift(today,-1)]){'id':d,'day':d,'courseId':'FND-01','minutes':30,'type':'learning','createdAt':nowIso()}];final l=t.lifetime();expect(l.current,2);expect(l.longest,2);expect(l.achieved,2);});
}
