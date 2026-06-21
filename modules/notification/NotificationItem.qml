import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.services as Services
import qs.theme

PanelWindow {
    id: popup
    required property var modelData
    
    // ZAPOBIEGANIE PUSTEMU PROSTOKĄTOWI:
    // Zapisujemy referencję i dane na stałe, by nie zniknęły gdy modelData stanie się null
    property var notification: modelData
    property string appIcon: ""
    property string appName: ""
    property string summary: ""
    property string body: ""
    property int expireTimeout: 5000

    Component.onCompleted: {
        if (modelData) {
            appIcon = modelData.appIcon ?? ""
            appName = modelData.appName ?? ""
            summary = modelData.summary ?? ""
            body = modelData.body ?? ""
            expireTimeout = modelData.expireTimeout > 0 ? modelData.expireTimeout * 1000 : 5000
        }
    }

    WlrLayershell.namespace: "popups"
    
    property int notificationIndex: {
        const idx = Services.NotificationService.notifications.indexOf(notification);
        return idx >= 0 ? idx : 0;
    }

    implicitWidth: 320
    implicitHeight: 80

    anchors {
        top: true
        right: true
    }
    margins.top: 10 + notificationIndex * 90
    margins.right: 10

    color: "transparent"

    // Główny kontener z ramką i tłem
    Rectangle {
        anchors.fill: parent
        radius: 5
        color: Colors.behind
        border.color: "#313244"
        border.width: 1

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1 // drobny inset dla estetyki ramki
            radius: 5
            color: Colors.background

            RowLayout {
                // Zamiast x i y, używamy kotwic i marginesów dla layoutu
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                // Ikona / Pierwsza litera
                Rectangle {
                    Layout.preferredWidth: 60
                    Layout.preferredHeight: 60
                    radius: 6
                    color: Colors.hover
                    Layout.alignment: Qt.AlignTop

                    Image {
                        anchors.fill: parent
                        anchors.margins: 4
                        source: popup.appIcon
                        fillMode: Image.PreserveAspectFit
                        visible: status === Image.Ready
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: parent.children[0].status !== Image.Ready
                        text: (popup.appName !== "" ? popup.appName[0] : "?").toUpperCase()
                        color: Colors.foreground
                        font.pixelSize: 16
                        font.weight: Font.Bold
                    }
                }

                // Teksty (Tytuł, Aplikacja, Treść)
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: popup.summary
                            color: Colors.foreground
                            font.pixelSize: 13
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Text {
                            text: popup.appName
                            color: Colors.foreground
                            font.pixelSize: 11
                        }
                    }

                    Text {
                        visible: popup.body !== ""
                        text: popup.body
                        color: Colors.foreground
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                        maximumLineCount: 3
                        elide: Text.ElideRight
                    }
                }

                // Przycisk Zamknij (X)
                Rectangle {
                    Layout.preferredWidth: 20
                    Layout.preferredHeight: 20
                    radius: 10
                    color: dismissHover.containsMouse ? "#f38ba8" : "transparent"
                    Layout.alignment: Qt.AlignTop

                    Text {
                        anchors.centerIn: parent
                        text: "×"
                        color: dismissHover.containsMouse ? "#1e1e2e" : Colors.foreground
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: dismissHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (popup.notification) {
                                Services.NotificationService.dismiss(popup.notification)
                            }
                        }
                    }
                }
            }
        }
    }

    Timer {
        interval: popup.expireTimeout
        running: true
        onTriggered: {
            if (popup.notification) {
                Services.NotificationService.expirePopup(popup.notification)
            }
        }
    }
}
