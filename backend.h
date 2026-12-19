#ifndef BACKEND_H
#define BACKEND_H

#include <QObject>
#include <QDebug>
#ifdef Q_OS_ANDROID
    #include <QJniObject>
    #include <QCoreApplication>
#endif
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>

#include "voiceengine.h"
#include "grammermodel.h"

class Backend : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QStringList inputDevices READ inputDevices NOTIFY inputDevicesChanged)
    Q_PROPERTY(int selectedInputDevice READ selectedInputDevice WRITE setSelectedInputDevice NOTIFY selectedInputDeviceChanged)

public:
    explicit Backend(GrammerModel *_grammerModel, QObject *parent = nullptr);
    Q_INVOKABLE void testSendMessage(const QString &messsage);

    QStringList inputDevices() const;
    int selectedInputDevice() const;
    void setSelectedInputDevice(int index);

public slots:
    void onQmlLoaded(void);
    void onStartStop(void);

private:
    VoiceEngine *voice = nullptr;
    bool voiceEngineInit = false;
    bool voiceEngineStarted = false;
    GrammerModel *grammerModel;
    QStringList m_inputDevices;
    int m_selectedInputDevice = -1;

    QString ensureModelAvailable(const QString &resourcePath, const QString &fileName);
    bool copyFileChunked(const QString &srcPath, const QString &dstPath);
    bool copyDirectoryRecursive(const QString &srcDirPath, const QString &dstDirPath);
    void askForPermission(const QStringList &permissions, int requestCode);

private slots:
    void resultFound(const QJsonDocument finalResultDoc);
    void onPartialResult(const QJsonDocument partialResultDoc);
    void refreshInputDevices();

signals:
    void voiceEngineChangeState(bool isInit,bool isStarted);
    void newResult(const QString &cmd);
    void partialResultChanged(const QString &cmd);
    void showMessage(bool success,const QString &msg);
    void inputDevicesChanged();
    void selectedInputDeviceChanged();
};

#endif // BACKEND_H
