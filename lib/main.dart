import 'package:flutter/material.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as zones;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'domain/tracker.dart';
import 'app/app.dart';
Future<void> main() async {WidgetsFlutterBinding.ensureInitialized();tz.initializeTimeZones();try{final name=(await FlutterTimezone.getLocalTimezone()).identifier;zones.getLocation(name);Tracker.defaultZone=name;}catch(_){/* OS-local fallback if zone lookup is unavailable. */}runApp(const PhysicsRoadmapApp());}
