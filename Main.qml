import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import HanRiverTemp

ApplicationWindow {
    id: window
    visible: true
    width: 650
    height: 500
    title: "한강 물온도 체크"

    background: Rectangle {
        color: "#0f172a"
    }

    readonly property real colSite: 0.32
    readonly property real colTemp: 0.22
    readonly property real colDate: 0.24
    readonly property real colTime: 0.22

    HanRiverController {
        id: controller
        Component.onCompleted: {
            fetchData() // 시작 시 최초 데이터 획득
        }
    }

    Popup {
        id: aboutPopup
        x: Math.round((window.width - width) / 2)
        y: Math.round((window.height - height) / 2)
        width: 450
        height: 350
        modal: true
        focus: true

        background: Rectangle {
            color: "#1e293b"
            radius: 10
            border.color: "#475569"
            border.width: 1
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            Text {
                text: "프로그램 정보 및 라이선스"
                font.pixelSize: 18
                font.bold: true
                color: "#f8fafc"
            }

            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                TextArea {
                    readOnly: true
                    color: "#cbd5e1"
                    font.pixelSize: 12
                    wrapMode: Text.Wrap
                    background: null // 배경 투명화
                    text: "<b>[데이터 출처]</b><br>" +
                          "본 프로그램은 서울 열린데이터광장(data.seoul.go.kr)의 '서울시 한강 및 주요지천 수질 측정 자료' API를 활용하여 제작되었습니다. (공공누리 제1유형)<br><br>" +
                          "<b>[오픈소스 라이선스]</b><br>" +
                          "본 프로그램은 The Qt Company의 Qt 6 오픈소스 버전을 사용하여 개발되었습니다.<br>" +
                          "Qt 6 is licensed under the GNU Lesser General Public License (LGPL) version 3.<br>" +
                          "자세한 라이선스 정보는 <a href='https://www.qt.io/licensing/'>Qt Licensing</a>에서 확인할 수 있습니다.<br><br>"
                    textFormat: Text.RichText // HTML 태그 인식

                    onLinkActivated: function(link) {
                        Qt.openUrlExternally(link)
                    }
                }
            }

            Button {
                Layout.alignment: Qt.AlignRight
                Layout.preferredWidth: 80
                Layout.preferredHeight: 32
                text: "닫기"
                onClicked: aboutPopup.close()
                background: Rectangle {
                    radius: 6
                    color: parent.pressed ? "#475569" : (parent.hovered ? "#334155" : "#0f172a")
                    border.color: "#64748b"
                }
                contentItem: Text {
                    text: parent.text
                    color: "#f8fafc"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        // 상단 헤더 영역
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 50

            ColumnLayout {
                spacing: 4
                Text {
                    text: "🌊 한강 수온 모니터"
                    font.pixelSize: 20
                    font.bold: true
                    color: "#f8fafc"
                }
                Text {
                    text: "실시간 서울시 주요 관측소 수온 데이터"
                    font.pixelSize: 11
                    color: "#64748b"
                }
            }

            Item { Layout.fillWidth: true }

            // 연결 상태 표시용 indicator
            RowLayout {
                spacing: 8
                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    color: controller.isLoading ? "#f59e0b" : (controller.hasError ? "#ef4444" : "#10b981")
                    Behavior on color { ColorAnimation { duration: 200 } }
                }
                Text {
                    text: controller.isLoading ? "연결 중" : (controller.hasError ? "오류 발생" : "정상 수신")
                    font.pixelSize: 11
                    color: controller.hasError ? "#fca5a5" : "#94a3b8"
                }
            }
        }

        // 테이블 헤더 영역
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 38
            color: "#1e293b"
            radius: 8

            Row {
                anchors.fill: parent
                anchors.leftMargin: 15
                anchors.rightMargin: 15

                Text {
                    width: parent.width * colSite
                    height: parent.height
                    text: "측정소"
                    color: "#94a3b8"
                    font.bold: true
                    font.pixelSize: 12
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: parent.width * colTemp
                    height: parent.height
                    text: "수온 (℃)"
                    color: "#94a3b8"
                    font.bold: true
                    font.pixelSize: 12
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: parent.width * colDate
                    height: parent.height
                    text: "측정일자"
                    color: "#94a3b8"
                    font.bold: true
                    font.pixelSize: 12
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: parent.width * colTime
                    height: parent.height
                    text: "측정시간"
                    color: "#94a3b8"
                    font.bold: true
                    font.pixelSize: 12
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        // 테이블 본문 영역
        ListView {
            id: listView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6
            model: controller.dataList

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 6
                visible: listView.count === 0 && !controller.isLoading

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: controller.hasError ? "데이터를 불러오지 못했습니다." : "표시할 데이터가 없습니다."
                    color: "#94a3b8"
                    font.pixelSize: 13
                    font.bold: true
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "인터넷 연결 상태를 확인한 뒤 새로고침을 눌러 주세요."
                    color: "#64748b"
                    font.pixelSize: 11
                }
            }

            ScrollBar.vertical: ScrollBar {
                width: 6
                active: true
                contentItem: Rectangle {
                    implicitWidth: 6
                    radius: 3
                    color: parent.pressed ? "#475569" : (parent.hovered ? "#334155" : "#1e293b")
                }
                background: Rectangle {
                    implicitWidth: 6
                    color: "transparent"
                }
            }

            delegate: Item {
                width: listView.width
                height: 48

                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: mouseArea.containsMouse ? "#334155" : "#1e293b" // 마우스 오버 시 하이라이트
                    border.color: mouseArea.containsMouse ? "#475569" : "transparent"
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 120 } }
                    Behavior on border.color { ColorAnimation { duration: 120 } }

                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                    }

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 15
                        anchors.rightMargin: 15

                        // 측정소명
                        Text {
                            width: parent.width * colSite
                            height: parent.height
                            text: modelData.site
                            color: "#f8fafc"
                            font.pixelSize: 13
                            font.bold: true
                            verticalAlignment: Text.AlignVCenter
                        }
                        // 수온
                        Text {
                            width: parent.width * colTemp
                            height: parent.height
                            text: modelData.temp
                            color: "#38bdf8"
                            font.pixelSize: 14
                            font.bold: true
                            verticalAlignment: Text.AlignVCenter
                        }
                        // 측정일자
                        Text {
                            width: parent.width * colDate
                            height: parent.height
                            text: modelData.date
                            color: "#cbd5e1" // Slate-300
                            font.pixelSize: 12
                            verticalAlignment: Text.AlignVCenter
                        }
                        // 측정시간
                        Text {
                            width: parent.width * colTime
                            height: parent.height
                            text: modelData.time
                            color: "#94a3b8"
                            font.pixelSize: 12
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }

        // 하단 상태 바 및 조작부
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            spacing: 10

            // 상태 텍스트
            Text {
                text: controller.status
                font.pixelSize: 11
                color: "#64748b"
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                elide: Text.ElideRight
            }

            // 정보 버튼
            Button {
                id: infoButton
                Layout.preferredWidth: 70
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                onClicked: aboutPopup.open()

                background: Rectangle {
                    radius: 6
                    color: infoButton.pressed ? "#334155" : (infoButton.hovered ? "#475569" : "transparent")
                    border.color: "#475569"
                    border.width: 1
                    Behavior on color { ColorAnimation { duration: 100 } }
                }

                contentItem: Text {
                    text: "정보"
                    color: "#cbd5e1"
                    font.bold: true
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // 새로고침 버튼
            Button {
                id: refreshButton
                Layout.preferredWidth: 110
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignVCenter
                enabled: !controller.isLoading
                onClicked: controller.fetchData()

                background: Rectangle {
                    radius: 6
                    color: refreshButton.pressed ? "#0369a1" : (refreshButton.hovered ? "#0ea5e9" : "#0284c7")
                    opacity: refreshButton.enabled ? 1.0 : 0.6
                    Behavior on color { ColorAnimation { duration: 100 } }
                }

                contentItem: RowLayout {
                    spacing: 0
                    Row {
                        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                        spacing: spinner.visible ? 8 : 0

                        // 로딩 스피너
                        Rectangle {
                            id: spinner
                            width: 12
                            height: 12
                            color: "transparent"
                            border.color: "#ffffff"
                            border.width: 1.5
                            radius: 6
                            visible: controller.isLoading

                            Rectangle {
                                width: 3
                                height: 3
                                color: "#0ea5e9"
                                radius: 1.5
                                anchors.top: parent.top
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            RotationAnimator {
                                target: spinner
                                from: 0
                                to: 360
                                duration: 800
                                running: spinner.visible
                                loops: Animation.Infinite
                            }
                        }

                        Text {
                            text: controller.isLoading ? "불러오는 중" : "새로고침"
                            color: "#ffffff"
                            font.bold: true
                            font.pixelSize: 12
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }
}