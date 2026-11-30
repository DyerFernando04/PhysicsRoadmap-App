#pragma once
#include "tracker.h"
#include <QWidget>
#include <functional>
class QStackedWidget; class QListWidget; class QScrollArea; class QVBoxLayout; class QComboBox; class QLineEdit; class QTreeWidget; class QLabel; class QPushButton; class QResizeEvent;
class Window : public QWidget {
public:
    explicit Window(bool smoke=false);
    bool smokeTest();
protected:
    void resizeEvent(QResizeEvent *event) override;
private:
    Tracker tracker;
    QString filePath, storageError, searchText, levelFilter="All", selectedCourse;
    int page=0, limit=40, statsDays=30;
    bool testing=false;
    QListWidget *nav=nullptr; QComboBox *mobileNav=nullptr; QScrollArea *scroll=nullptr;
    QVBoxLayout *body=nullptr; QWidget *content=nullptr;
    void render(); void navigate(int i); void applyTheme(); bool persist();
    void heading(const QString &title,const QString &subtitle={});
    void text(const QString &s); void section(const QString &s);
    void action(const QString &name,const std::function<void()> &fn);
    void bar(int n,int total);
    void overview(); void curriculum(); void paths(); void activity(); void statistics(); void achievements(); void settings(); void about();
    void topicRow(const Topic &t); void openCourse(const QString &id); void heatmap();
};
