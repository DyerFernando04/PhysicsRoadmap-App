import 'package:flutter/material.dart';
import 'theme.dart';
import '../features/pages.dart';
import '../domain/catalog.dart';
import '../domain/tracker.dart';
import '../data/storage.dart';
import 'dart:async';

class PhysicsRoadmapApp extends StatefulWidget {
  const PhysicsRoadmapApp({super.key,this.initialTracker});
  final Tracker? initialTracker;
  @override
  State<PhysicsRoadmapApp> createState() => _PhysicsRoadmapAppState();
}

class _PhysicsRoadmapAppState extends State<PhysicsRoadmapApp> {
  Tracker? tracker;
  LocalStorage? storage;
  String? warning;
  bool blocked=false;
  Future<void> pending=Future<void>.value();
  Timer? ticker;
  @override
  void initState(){super.initState();if(widget.initialTracker!=null){tracker=widget.initialTracker;return;}load();ticker=Timer.periodic(const Duration(minutes:1),(_){if(mounted)setState((){});});}
  @override
  void dispose(){ticker?.cancel();super.dispose();}
  Future<void> load() async {
    try {
      final catalog=await Catalog.load();
      try {storage=await LocalStorage.open(); final data=await storage!.read(); if(!await storage!.file.exists())await storage!.write(Tracker(catalog,data).export()); if(mounted)setState(()=>tracker=Tracker(catalog,data));}
      catch(e){if(mounted)setState((){tracker=Tracker(catalog,Tracker.fresh());blocked=true;warning='Saved data could not be opened. Restore a backup to resume saving: $e';});}
    }catch(e){if(mounted)setState(()=>warning='Curriculum could not be loaded: $e');}
  }
  void update(VoidCallback edit,{bool? recovery}){
    if(blocked&&recovery!=true)return;
    setState(edit);
    if(widget.initialTracker!=null)return;
    final raw=tracker!.export();
    pending=pending.then((_)async{
      try {storage??=await LocalStorage.open();await storage!.write(raw,recovery:recovery==true);if(mounted)setState((){blocked=false;warning=null;});}
      catch(e){if(mounted)setState((){blocked=true;warning='Saving failed. Export your current data before closing: $e';});}
    });
  }
  ThemeMode get mode=>switch(tracker?.data['theme']){'light'=>ThemeMode.light,'dark'=>ThemeMode.dark,_=>ThemeMode.system};
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,title:'Physics Roadmap',theme:RoadmapTheme.build(Brightness.light),darkTheme:RoadmapTheme.build(Brightness.dark),themeMode:mode,
    home:tracker==null?Scaffold(body:Center(child:warning==null?const CircularProgressIndicator():Text(warning!))):RoadmapShell(tracker:tracker!,change:update,warning:warning,blocked:blocked,themeMode:mode,onThemeChanged:(m)=>update(()=>tracker!.data['theme']=m.name)),
  );
}

class _Destination {
  const _Destination(this.label, this.icon, this.description);
  final String label;
  final IconData icon;
  final String description;
}

const _destinations = <_Destination>[
  _Destination('Overview', Icons.dashboard_outlined, 'Your learning journey'),
  _Destination('Curriculum', Icons.menu_book_outlined, 'Explore the physics curriculum'),
  _Destination('Learning Paths', Icons.route_outlined, 'Follow a structured learning path'),
  _Destination('Activity', Icons.calendar_today_outlined, 'Track your study habits'),
  _Destination('Statistics', Icons.bar_chart_outlined, 'Understand your progress'),
  _Destination('Achievements', Icons.emoji_events_outlined, 'Celebrate learning milestones'),
  _Destination('Settings', Icons.settings_outlined, 'Personalize your workspace'),
  _Destination('About', Icons.info_outline, 'About this application'),
];

class RoadmapShell extends StatefulWidget {
  const RoadmapShell({super.key, required this.themeMode, required this.onThemeChanged,required this.tracker,required this.change,required this.warning,required this.blocked});
  final Tracker tracker;
  final Change change;
  final String? warning;
  final bool blocked;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  @override
  State<RoadmapShell> createState() => _RoadmapShellState();
}

class _RoadmapShellState extends State<RoadmapShell> {
  int _selected = 0;
  static const _quick = <int>[0, 1, 3, 4];
  void _select(int index) => _go(index);

  Course? course;
  String? topic;
  void openCourse(Course c,[String? t])=>setState((){_selected=1;course=c;topic=t;});
  Tracker get t=>widget.tracker;
  void _go(int index)=>setState((){_selected=index;course=null;topic=null;});
  Widget _page() => switch (_selected) {
    0=>OverviewPage(t:t,change:widget.change,open:openCourse,onExplore:()=>_go(1),settings:()=>_go(6)),
    1=>course==null?CurriculumPage(t:t,open:openCourse):CoursePage(key:ValueKey('${course!.id}:$topic'),t:t,c:course!,target:topic,change:widget.change,open:openCourse,back:()=>_go(1)),
    2=>PathsPage(t:t,change:widget.change,open:openCourse),
    3=>ActivityPage(t:t,change:widget.change),
    4=>StatisticsPage(t:t),
    5=>AchievementsPage(t:t),
    6=>SettingsPage(t:t,change:widget.change,mode:widget.themeMode,onChanged:widget.onThemeChanged),
    7=>const AboutPage(),
    _=>const SizedBox.shrink(),
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(builder: (context, constraints) {
      final desktop = constraints.maxWidth >= 800;
      final extended = constraints.maxWidth >= 1050;
      return Scaffold(
        appBar: AppBar(title: Row(children: [
          Icon(Icons.science_outlined, color: colors.primary), const SizedBox(width: 10),
          const Flexible(child: Text('Physics Roadmap', overflow: TextOverflow.ellipsis)),
        ]), actions: [
          IconButton(tooltip: 'Toggle theme', onPressed: () => widget.onThemeChanged(Theme.of(context).brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark), icon: Icon(Theme.of(context).brightness == Brightness.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined)),
          const SizedBox(width: 8),
        ]),
        body: SafeArea(top: false, child: Column(children:[
          if(widget.warning!=null) MaterialBanner(content:Text(widget.warning!),actions:[TextButton(onPressed:()=>_go(6),child:const Text("Settings"))]),
          Expanded(child:Row(children: [
          if (desktop) ...[
            NavigationRail(extended: extended, minExtendedWidth: 220, selectedIndex: _selected, onDestinationSelected: _select,
              scrollable: true,
              destinations: [for (final item in _destinations) NavigationRailDestination(icon: Icon(item.icon), label: Text(item.label))]),
            VerticalDivider(width: 1, color: colors.outline),
          ],
          Expanded(child: Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1100), child: SingleChildScrollView(
            key: ValueKey<String>("$_selected:${course?.id}:$topic"), padding: EdgeInsets.all(desktop ? 28 : 16), child: _page(),
          )))),
        ]))])),
        bottomNavigationBar: desktop ? null : NavigationBar(
          selectedIndex: _quick.contains(_selected) ? _quick.indexOf(_selected) : 4,
          onDestinationSelected: (index) { if (index == 4) { _more(context); } else { _select(_quick[index]); } },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Learn'),
            NavigationDestination(icon: Icon(Icons.calendar_today_outlined), label: 'Activity'),
            NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Stats'),
            NavigationDestination(icon: Icon(Icons.menu), label: 'More'),
          ],
        ),
      );
    });
  }

  Future<void> _more(BuildContext context) async {
    final selected = await showModalBottomSheet<int>(context: context, showDragHandle: true, builder: (context) => SafeArea(child: ListView(shrinkWrap: true, children: [
      for (var i = 0; i < _destinations.length; i++) if (!_quick.contains(i)) ListTile(
        leading: Icon(_destinations[i].icon), title: Text(_destinations[i].label), selected: i == _selected,
        onTap: () => Navigator.of(context).pop(i),
      ),
    ])));
    if (mounted && selected != null) _select(selected);
  }
}
