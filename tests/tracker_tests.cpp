#include "tracker.h"
#include <QCoreApplication>
#include <QTemporaryDir>
#include <QFile>
#include <iostream>
#include <stdexcept>
static void check(bool ok,const char *msg){if(!ok)throw std::runtime_error(msg);}
int main(int argc,char **argv){QCoreApplication app(argc,argv);try{
 Tracker t(Tracker::bundledCatalog());check(t.courses.size()==56,"course count");check(t.topics.size()==2679,"topic count");check(t.catalog.value("paths").toArray().size()==4,"path count");for(const auto &c:t.courses){for(auto id:c.required)check(t.courseIndex.contains(id),"missing prerequisite");for(auto id:c.recommended)check(t.courseIndex.contains(id),"missing recommended prerequisite");}for(auto p:t.catalog.value("paths").toArray())for(auto id:p.toObject().value("courseIds").toArray())check(t.courseIndex.contains(id.toString()),"missing path course");
 auto id=t.topics.first().id;auto today=t.today();t.setTopic(id,2);check(t.totalDone()==1&&t.priorCount()==1&&t.activity().isEmpty(),"prior knowledge");t.setTopic(id,1);check(t.totalDone()==1&&t.priorCount()==0&&t.activity().value(today).topics==1,"studied topic");t.setTopic(id,0);check(t.totalDone()==0&&t.activity().isEmpty(),"undo completion");
 t.data=Tracker::fresh(today.addDays(-3));auto h=t.habits();h["goals"]=QJsonArray{QJsonObject{{"effectiveFrom",today.addDays(-3).toString(Qt::ISODate)},{"mode","time"},{"minutes",60},{"topics",3},{"studyDays",QJsonArray{today.addDays(-3).dayOfWeek()-1,today.addDays(-1).dayOfWeek()-1,today.dayOfWeek()-1}}}};t.data["habits"]=h;t.addSession(t.courses.first().id,60,today.addDays(-3),"learning");t.addSession(t.courses.first().id,60,today.addDays(-1),"review");auto s=t.summary();check(s.current==2&&s.longest==2&&s.minutes==120&&s.reviews==1,"rest day and unfinished today");
 t.saveGoal({{"mode","both"},{"minutes",30},{"topics",1},{"studyDays",QJsonArray{0,1,2,3,4,5,6}}});check(t.goals().last().toObject().value("effectiveFrom").toString()==today.addDays(1).toString(Qt::ISODate),"goal effective tomorrow");
 Tracker restored(Tracker::bundledCatalog());QString err;check(restored.restore(t.backup(),err),"backup round trip");check(restored.data==t.data,"backup equality");auto snapshot=restored.data;check(!restored.restore("{\"completed\":{}}",err)&&restored.data==snapshot,"invalid restore non destructive");QTemporaryDir dir;check(dir.isValid(),"temp directory");auto path=dir.filePath("progress.json");check(t.save(path,err),"atomic save");QFile f(path);check(f.open(QIODevice::ReadOnly)&&restored.restore(f.readAll(),err),"read persisted backup");
 std::cout<<"Curriculum, prerequisites, paths, progress, prior knowledge, rest days, goals, backup and persistence passed.\n";return 0;}catch(const std::exception &e){std::cerr<<e.what()<<'\n';return 1;}}
