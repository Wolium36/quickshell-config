import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services as Services
import qs.widgets
import qs.theme

CustomPanel {
    id: topLevel
    
    Item {
        id: panel
        width: 360
        // Dynamiczna wysokość całego okna: nagłówek (ok. 40px) + lista powiadomień
        height: Math.min(contentCol.spacing + headerRow.implicitHeight + (Services.NotificationService.notifications.length === 0 ? emptyText.implicitHeight + 40 : notifListView.contentHeight) + 24, 500)

        ColumnLayout {
            id: contentCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 12
            }
            spacing: 12

            // ── HEADER (Tytuł + Clear All + DND) ──
            RowLayout {
                id: headerRow
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: "Notifications"
                    color: Colors.foreground
                    font.pixelSize: 15
                    font.weight: Font.Bold
                    Layout.fillWidth: true
                }

                // Przycisk "Clear All"
                Text {
                    visible: Services.NotificationService.notifications.length > 0
                    text: "Clear All"
                    color: clearAllMouse.containsMouse ? Colors.red : Colors.inactive
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    
                    MouseArea {
                        id: clearAllMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            for (var i = Services.NotificationService.notifications.length - 1; i >= 0; i--) {
                                Services.NotificationService.dismiss(Services.NotificationService.notifications[i]);
                            }
                        }
                    }
                }

                // DND Toggle Switch
                Rectangle {
                    width: 36
                    height: 20
                    radius: 10
                    color: Services.NotificationService.doNotDisturb ? "#f38ba8" : "#a6e3a1"

                    Rectangle {
                        x: Services.NotificationService.doNotDisturb ? 17 : 3
                        anchors.verticalCenter: parent.verticalCenter
                        width: 14
                        height: 14
                        radius: 7
                        color: "#1e1e2e"

                        Behavior on x {
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Services.NotificationService.doNotDisturb = !Services.NotificationService.doNotDisturb
                    }
                }
            }

            // ── EMPTY STATE ──
            Text {
                id: emptyText
                visible: Services.NotificationService.notifications.length === 0
                text: "No notifications"
                color: Colors.inactive ?? "#6c7086"
                font.pixelSize: 13
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 20
                Layout.bottomMargin: 20
            }

            // ── LISTA POWIADOMIEŃ (ListView z automatyczną wysokością) ──
            ListView {
                id: notifListView
                visible: Services.NotificationService.notifications.length > 0
                Layout.fillWidth: true
                // Ustala wysokość na podstawie zawartości, ale nie więcej niż limit okna (minus nagłówek)
                Layout.preferredHeight: Math.min(contentHeight, 400)
                model: Services.NotificationService.notifications
                spacing: 8
                clip: true
                interactive: contentHeight > height // Przewijanie myszką działa tylko gdy lista jest długa

                delegate: Rectangle {
                    required property QtObject modelData
                    
                    width: notifListView.width
                    height: notifRow.implicitHeight + 16
                    radius: 8
                    color: Colors.secondary

                    RowLayout {
                        id: notifRow
                        anchors {
                            left: parent.left
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                            margins: 10
                        }
                        spacing: 12

                        // App Icon
                        Rectangle {
                            width: 36
                            height: 36
                            radius: 6
                            color: Colors.hover
                            Layout.alignment: Qt.AlignTop

                            Image {
                                anchors.fill: parent
                                anchors.margins: 4
                                source: modelData.appIcon ?? ""
                                fillMode: Image.PreserveAspectFit
                                visible: status === Image.Ready
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: parent.children[0].status !== Image.Ready
                                text: (modelData.appName ?? "?")[0].toUpperCase()
                                color: Colors.foreground
                                font.pixelSize: 14
                                font.weight: Font.Bold
                            }
                        }

                        // Tekst powiadomienia
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Layout.alignment: Qt.AlignTop

                            RowLayout {
                                Layout.fillWidth: true

                                Text {
                                    text: modelData.summary ?? ""
                                    color: Colors.foreground
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: modelData.appName ?? ""
                                    color: Colors.inactive ?? "#a6adc8"
                                    font.pixelSize: 10
                                }
                            }

                            Text {
                                visible: (modelData.body ?? "") !== ""
                                text: modelData.body ?? ""
                                color: Colors.foreground
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }
                        }

                        // Przycisk usuwania (X)
                        Rectangle {
                            width: 22
                            height: 22
                            radius: 11
                            color: dismissHover.containsMouse ? "#f38ba8" : "transparent"
                            Layout.alignment: Qt.AlignTop

                            Text {
                                anchors.centerIn: parent
                                text: "×"
                                color: dismissHover.containsMouse ? "#1e1e2e" : Colors.foreground
                                font.pixelSize: 16
                                anchors.verticalCenterOffset: -1 
                            }

                            MouseArea {
                                id: dismissHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Services.NotificationService.dismiss(modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
