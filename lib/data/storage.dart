import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../domain/catalog.dart';
import '../domain/tracker.dart';

class LocalStorage {
  LocalStorage(this.file);
  final File file;
  static Future<LocalStorage> open() async {
    final base=await getApplicationSupportDirectory();
    final dir=Directory('${base.path}${Platform.pathSeparator}PhysicsRoadmap');
    await dir.create(recursive:true);
    return LocalStorage(File('${dir.path}${Platform.pathSeparator}progress.json'));
  }
  Future<Json> read() async => await file.exists()?Tracker.parse(await file.readAsString()):Tracker.fresh();
  Future<void> write(String raw,{bool recovery=false}) async {
    if(recovery&&await file.exists())await file.copy('${file.path}.recovery');
    final temp=File('${file.path}.tmp');await temp.writeAsString(raw,flush:true);await temp.rename(file.path);
  }
}
