import 'package:flutter/material.dart';

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: Theme.of(context).colorScheme.outline)),
    child: child,
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, this.subtitle, {super.key});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
    const SizedBox(height: 6), Text(subtitle, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
    const SizedBox(height: 22),
  ]);
}

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key, required this.onExplore});
  final VoidCallback onExplore;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const PageHeading('Your learning journey', 'From fundamentals to research.'),
      Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.science_outlined, color: theme.colorScheme.primary, size: 36), const SizedBox(height: 12),
        Text('Welcome to Physics Roadmap', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8), const Text('A new, offline-first application for structured physics learning. This is the first native development preview.'),
        const SizedBox(height: 16), FilledButton.icon(onPressed: onExplore, icon: const Icon(Icons.menu_book_outlined), label: const Text('Explore curriculum')),
      ])),
      const SizedBox(height: 16),
      LayoutBuilder(builder: (context, box) {
        final width = box.maxWidth >= 520 ? (box.maxWidth - 12) / 2 : box.maxWidth;
        return Wrap(spacing: 12, runSpacing: 12, children: [
          SizedBox(width: width, child: const _Metric(label: 'Curriculum reference', value: '56 courses', icon: Icons.menu_book_outlined)),
          SizedBox(width: width, child: const _Metric(label: 'Topics in web reference', value: '2,679', icon: Icons.account_tree_outlined)),
          SizedBox(width: width, child: const _Metric(label: 'Progress tracking', value: 'Planned', icon: Icons.show_chart)),
          SizedBox(width: width, child: const _Metric(label: 'Study sessions', value: 'Planned', icon: Icons.timer_outlined)),
        ]);
      }),
      const SizedBox(height: 16),
      const Panel(child: Text('Development preview • No account or network required. Personal progress and content storage are not enabled yet.')),
    ]);
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon});
  final String label, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Expanded(child: Text(label)), Icon(icon, color: Theme.of(context).colorScheme.primary)]),
    const SizedBox(height: 12), Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
  ]));
}

class CurriculumPreviewPage extends StatelessWidget {
  const CurriculumPreviewPage({super.key});
  static const levels = <String>['Pre-University Foundations', 'Introductory Physics', 'Intermediate Undergraduate Physics', 'Advanced Undergraduate Physics', 'Graduate Physics', 'Specializations & Research'];
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const PageHeading('Curriculum', 'Reference structure from the original web project. Full course data will be imported in a later milestone.'),
    for (var i = 0; i < levels.length; i++) ...[
      Panel(child: Row(children: [
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(10)), child: Text('0$i', style: TextStyle(color: Theme.of(context).colorScheme.onSecondaryContainer, fontWeight: FontWeight.bold))),
        const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(levels[i], style: Theme.of(context).textTheme.titleMedium), Text(i == 5 ? 'Planned specializations' : 'Course import pending')]))
      ])), const SizedBox(height: 10),
    ],
  ]);
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.mode, required this.onChanged});
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const PageHeading('Settings', 'Customize your learning workspace.'),
    Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Appearance', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8),
      const Text('Quantum Violet · Theme changes apply for this session only.'), const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [for (final option in ThemeMode.values) ChoiceChip(label: Text(switch(option) {ThemeMode.system => 'System', ThemeMode.light => 'Light', ThemeMode.dark => 'Dark'}), selected: mode == option, onSelected: (_) => onChanged(option))]),
    ])),
  ]);
}

class PlannedPage extends StatelessWidget {
  const PlannedPage({super.key, required this.title, required this.description, required this.icon});
  final String title, description;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [PageHeading(title, description), Panel(child: Column(children: [Icon(icon, size: 42, color: Theme.of(context).colorScheme.primary), const SizedBox(height: 12), Text('Planned feature', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 8), const Text('This section is a navigation placeholder. Its functionality is not implemented in this preview.', textAlign: TextAlign.center)]))]);
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [PageHeading('About', 'Physics Roadmap · v0.0.1'), Panel(child: Text('Native Flutter development preview. Built as a separate project from the React web prototype. This release validates the application shell and cloud build pipeline; it does not yet implement learning or storage features.'))]);
}
