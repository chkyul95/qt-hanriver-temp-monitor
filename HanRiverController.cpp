#include "HanRiverController.h"
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QDateTime>
#include <QNetworkRequest>

HanRiverController::HanRiverController(QObject *parent)
    : QObject(parent)
    , m_networkManager(new QNetworkAccessManager(this))
    , m_status("대기 중...")
    , m_isLoading(false)
    , m_hasError(false)
{
    connect(m_networkManager, &QNetworkAccessManager::finished, this, &HanRiverController::onResult);
}

HanRiverController::~HanRiverController() {}

void HanRiverController::fetchData() {
    setIsLoading(true);
    setStatus("데이터를 가져오는 중...");

    QString apiKey = "sample";
    QUrl url("http://openapi.seoul.go.kr:8088/" + apiKey + "/json/WPOSInformationTime/1/4/");

    QNetworkRequest request(url);
    m_networkManager->get(request);
}

void HanRiverController::onResult(QNetworkReply *reply) {
    setIsLoading(false);

    if (reply->error() != QNetworkReply::NoError) {
        setHasError(true);
        setStatus("네트워크 오류: " + reply->errorString());
        reply->deleteLater();
        return;
    }

    QByteArray responseData = reply->readAll();
    reply->deleteLater();

    parseJson(responseData);
}

void HanRiverController::parseJson(const QByteArray &data) {
    QJsonParseError parseError;
    QJsonDocument doc = QJsonDocument::fromJson(data, &parseError);

    if (parseError.error != QJsonParseError::NoError) {
        setHasError(true);
        setStatus("JSON 파싱 에러: " + parseError.errorString());
        return;
    }

    QJsonObject rootObj = doc.object();

    if (rootObj.contains("WPOSInformationTime")) {
        QJsonObject wposObj = rootObj["WPOSInformationTime"].toObject();

        if (wposObj.contains("row")) {
            QJsonArray rows = wposObj["row"].toArray();
            QVariantList newList;

            for (const QJsonValue &value : rows) {
                QJsonObject item = value.toObject();
                QString site = item.value("MSRSTN_NM").toString("알 수 없음");
                QString temp = item.value("WATT").toString("N/A");
                QString date = item.value("YMD").toString("N/A");
                QString time = item.value("HR").toString("N/A");

                if (date.length() == 8) {
                    date = QString("%1-%2-%3")
                    .arg(date.left(4))
                        .arg(date.mid(4, 2))
                        .arg(date.mid(6, 2));
                }

                QVariantMap map;
                map["site"] = site;
                map["temp"] = temp != "N/A" ? temp + " ℃" : "N/A";
                map["date"] = date;
                map["time"] = time;
                newList.append(map);
            }

            m_dataList = newList;
            emit dataListChanged();
            setHasError(false);

            setStatus(QString("업데이트 완료 (%1)").arg(QDateTime::currentDateTime().toString("hh:mm:ss")));
        } else if (wposObj.contains("RESULT")) {
            QJsonObject resultObj = wposObj["RESULT"].toObject();
            setHasError(true);
            QString code = resultObj.value("CODE").toString("알 수 없음");
            QString msg = resultObj.value("MESSAGE").toString("알 수 없음");
            setStatus(QString("API 실패 - 코드: %1, 메시지: %2").arg(code, msg));
        }
    } else if (rootObj.contains("RESULT")) {
        QJsonObject resultObj = rootObj["RESULT"].toObject();
        setHasError(true);
        QString code = resultObj.value("CODE").toString("알 수 없음");
        QString msg = resultObj.value("MESSAGE").toString("알 수 없음");
        setStatus(QString("API 실패 - 코드: %1, 메시지: %2").arg(code, msg));
    } else {
        setHasError(true);
        setStatus("예상치 못한 응답 형식입니다.");
    }
}

void HanRiverController::setStatus(const QString &status) {
    if (m_status != status) {
        m_status = status;
        emit statusChanged();
    }
}

void HanRiverController::setIsLoading(bool isLoading) {
    if (m_isLoading != isLoading) {
        m_isLoading = isLoading;
        emit isLoadingChanged();
    }
}

void HanRiverController::setHasError(bool hasError) {
    if (m_hasError != hasError) {
        m_hasError = hasError;
        emit hasErrorChanged();
    }
}