#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QIcon>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QIcon icon(":/qt/qml/RTPlayer/assets/images/logo.png");
    if(!icon.isNull())
    {
        app.setWindowIcon(icon);
    }

    QCoreApplication::setOrganizationName("RTStudio");
    QCoreApplication::setApplicationName("RTPlayer");

    qSetMessagePattern("[%{time hh:mm:ss.zzz}] [%{type}] [%{file}:%{line}] %{message}");

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("RTPlayer", "Main");

    return QGuiApplication::exec();
}
