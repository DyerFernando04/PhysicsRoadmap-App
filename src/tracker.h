#pragma once
#include <QJsonObject>
#include <QJsonArray>
#include <QDate>
#include <QHash>
#include <QMap>
#include <QStringList>
#include <QVector>
#include <QPair>

struct Topic { QString id, title, course, block, unit, search; };
struct Course { QString id, title, level; QStringList required, recommended; QVector<int> topics; };
struct DayActivity { int minutes=0, topics=0; };
struct Summary { int current=0,longest=0,minutes=0,active=0,achieved=0,topics=0,reviews=0; };
class Tracker {
public:
    QJsonObject catalog, data;
    QVector<Course> courses;
    QVector<Topic> topics;
    QHash<QString,int> courseIndex, topicIndex;
    static QJsonObject fresh(const QDate &day=QDate::currentDate());
    explicit Tracker(const QByteArray &catalogBytes);
    static QByteArray bundledCatalog();
    static QString stamp();
    QDate today() const;
    QJsonObject habits() const { return data.value("habits").toObject(); }
    QJsonObject completed() const { return data.value("completed").toObject(); }
    QJsonObject prior() const { return data.value("prior").toObject(); }
    QJsonArray goals() const { return habits().value("goals").toArray(); }
    QJsonArray sessions() const { return habits().value("sessions").toArray(); }
    bool done(const QString &id) const { return completed().contains(id); }
    int count(const Course &c) const;
    int totalDone() const;
    int priorCount() const;
    int finishedCourses() const;
    QStringList pathIds() const;
    int resume() const;
    void setTopic(const QString &id, int status);
    QJsonObject goalAt(const QDate &day) const;
    QMap<QDate,DayActivity> activity() const;
    bool scheduled(const QDate &day) const;
    double progress(const QDate &day,const DayActivity &a) const;
    Summary summary(int days=0) const;
    void saveGoal(QJsonObject goal);
    void addSession(const QString &course,int minutes,const QDate &day,const QString &type);
    void removeSession(const QString &id);
    QByteArray backup() const;
    bool restore(const QByteArray &raw,QString &error);
    bool save(const QString &path,QString &error) const;
};
