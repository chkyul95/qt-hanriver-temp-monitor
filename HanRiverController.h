#pragma once

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

class HanRiverController : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)
    Q_PROPERTY(bool isLoading READ isLoading NOTIFY isLoadingChanged)
    Q_PROPERTY(bool hasError READ hasError NOTIFY hasErrorChanged)
    Q_PROPERTY(QVariantList dataList READ dataList NOTIFY dataListChanged)
    QML_ELEMENT

public:
    explicit HanRiverController(QObject *parent = nullptr);
    ~HanRiverController();

    QString status() const { return m_status; }
    bool isLoading() const { return m_isLoading; }
    bool hasError() const { return m_hasError; }
    QVariantList dataList() const { return m_dataList; }

    Q_INVOKABLE void fetchData();

signals:
    void statusChanged();
    void isLoadingChanged();
    void hasErrorChanged();
    void dataListChanged();

private slots:
    void onResult(QNetworkReply *reply);

private:
    void parseJson(const QByteArray &data);
    void setStatus(const QString &status);
    void setIsLoading(bool isLoading);
    void setHasError(bool hasError);

    QNetworkAccessManager *m_networkManager;
    QString m_status;
    bool m_isLoading;
    bool m_hasError;
    QVariantList m_dataList;
};