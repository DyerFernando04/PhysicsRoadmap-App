import 'dart:convert';
import 'package:flutter/services.dart';

typedef Json = Map<String, dynamic>;
Json object(Object? value) => Map<String, dynamic>.from(value as Map<Object?, Object?>);
List<Json> objects(Object? value) => (value as List<Object?>).map(object).toList();
List<String> strings(Object? value) => List<String>.from(value as List<Object?>);
String str(Json j, String key) => j[key] as String;

class Topic {
  Topic(this.id, this.title, this.courseId, this.blockId, this.unitId, this.block, this.unit, this.search);
  final String id, title, courseId, blockId, unitId, block, unit, search;
}
class Course {
  Course(this.raw) {
    for (final b in objects(raw['blocks'])) {
      for (final u in objects(b['units'])) {
        for (final t in objects(u['topics'])) {
          topics.add(Topic(str(t,'id'),str(t,'title'),id,str(b,'id'),str(u,'id'),str(b,'title'),str(u,'title'), '${t['title']} ${t['id']} $title $id'.toLowerCase()));
        }
      }
    }
  }
  final Json raw;
  final List<Topic> topics = [];
  String get id => str(raw,'id');
  String get title => str(raw,'title');
  String get level => str(raw,'level');
  List<Json> get blocks => objects(raw['blocks']);
  List<String> prerequisites(String kind) => strings(object(raw['prerequisites'])[kind]);
}
class Catalog {
  Catalog(Json data): levels=objects(object(data['manifest'])['levels']), paths=objects(data['paths']), courses=objects(data['courses']).map(Course.new).toList() {
    for(final c in courses){
      if(byCourse.containsKey(c.id)) throw const FormatException('Duplicate course');
      byCourse[c.id]=c;
      for(final t in c.topics){if(byTopic.containsKey(t.id)) throw const FormatException('Duplicate topic'); byTopic[t.id]=t;}
    }
  }
  final List<Json> levels, paths;
  final List<Course> courses;
  final Map<String,Course> byCourse={};
  final Map<String,Topic> byTopic={};
  static Future<Catalog> load() async => Catalog(object(jsonDecode(await rootBundle.loadString('assets/curriculum.json'))));
}
