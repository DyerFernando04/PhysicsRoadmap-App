import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physics_roadmap/app/app.dart';

void main() {
  testWidgets('desktop shell navigates to curriculum and changes theme', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const PhysicsRoadmapApp());
    await tester.pumpAndSettle();
    expect(find.text('Your learning journey'), findsOneWidget);
    expect(find.byType(NavigationRail), findsOneWidget);
    await tester.tap(find.text('Explore curriculum'));
    await tester.pumpAndSettle();
    expect(find.text('Pre-University Foundations'), findsOneWidget);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);
    expect(tester.takeException(), isNull);
  });
  testWidgets('mobile navigation and more menu work at 360 pixels', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const PhysicsRoadmapApp());
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    expect(find.text('Physics Roadmap · v0.0.1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
