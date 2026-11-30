#include "window.h"
#include <QApplication>
#include <QIcon>
#include <QMessageBox>
#include <exception>
int main(int argc,char **argv){QApplication app(argc,argv);app.setOrganizationName("PhysicsRoadmap");app.setApplicationName("Physics Roadmap");app.setApplicationVersion("0.1.0");app.setStyle("Fusion");bool smoke=app.arguments().contains("--smoke-test");try{Window w(smoke);app.setWindowIcon(QIcon(":/app_icon.ico"));if(smoke)return w.smokeTest()?0:1;w.show();return app.exec();}catch(const std::exception &e){if(!smoke)QMessageBox::critical(nullptr,"Physics Roadmap",QString::fromUtf8(e.what()));return 1;}}
