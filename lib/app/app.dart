import 'package:flutter/material.dart';
import 'theme.dart';
import '../features/pages.dart';

class PhysicsRoadmapApp extends StatefulWidget {
  const PhysicsRoadmapApp({super.key});
  @override
  State<PhysicsRoadmapApp> createState() => _PhysicsRoadmapAppState();
}

class _PhysicsRoadmapAppState extends State<PhysicsRoadmapApp> {
  ThemeMode _themeMode = ThemeMode.system;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Physics Roadmap',
    theme: RoadmapTheme.build(Brightness.light),
    darkTheme: RoadmapTheme.build(Brightness.dark),
    themeMode: _themeMode,
    home: RoadmapShell(themeMode: _themeMode, onThemeChanged: (mode) => setState(() => _themeMode = mode)),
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
  const RoadmapShell({super.key, required this.themeMode, required this.onThemeChanged});
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  @override
  State<RoadmapShell> createState() => _RoadmapShellState();
}

class _RoadmapShellState extends State<RoadmapShell> {
  int _selected = 0;
  static const _quick = <int>[0, 1, 3, 4];
  void _select(int index) => setState(() => _selected = index);

  Widget _page() => switch (_selected) {
    0 => OverviewPage(onExplore: () => _select(1)),
    1 => const CurriculumPreviewPage(),
    6 => SettingsPage(mode: widget.themeMode, onChanged: widget.onThemeChanged),
    7 => const AboutPage(),
    _ => PlannedPage(title: _destinations[_selected].label, description: _destinations[_selected].description, icon: _destinations[_selected].icon),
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
        body: SafeArea(top: false, child: Row(children: [
          if (desktop) ...[
            NavigationRail(extended: extended, minExtendedWidth: 220, selectedIndex: _selected, onDestinationSelected: _select,
              scrollable: true,
              destinations: [for (final item in _destinations) NavigationRailDestination(icon: Icon(item.icon), label: Text(item.label))]),
            VerticalDivider(width: 1, color: colors.outline),
          ],
          Expanded(child: Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1100), child: SingleChildScrollView(
            key: ValueKey<int>(_selected), padding: EdgeInsets.all(desktop ? 28 : 16), child: _page(),
          )))),
        ])),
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
