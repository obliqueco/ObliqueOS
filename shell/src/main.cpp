#include <QGuiApplication>
#include <QProcess>
#include <QQmlApplicationEngine>
#include <QQmlContext>
class Launcher : public QObject {
    Q_OBJECT
public:
    Q_INVOKABLE void open(const QString &name) {
        QString p, a;
        if (name == "Files") { p = "xdg-open"; a = "/home/oblique"; }
        else if (name == "Terminal") p = "x-terminal-emulator";
        else if (name == "Notes") { p = "xdg-open"; a = "/home/oblique/Notes.txt"; }
        else return;
        QProcess::startDetached(p, a.isEmpty() ? QStringList() : QStringList{a});
    }
};
int main(int argc,char **argv){ qputenv("QT_WAYLAND_APP_ID","ObliqueShell"); QGuiApplication app(argc,argv); QQmlApplicationEngine engine; Launcher launcher; engine.rootContext()->setContextProperty("launcher",&launcher); engine.loadFromModule("ObliqueShell","Main"); if(engine.rootObjects().isEmpty()) return 1; return app.exec(); }
#include "main.moc"
