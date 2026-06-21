import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import qs.widgets
import qs.theme
import qs.services as Services

CustomPanel {
    id: topLevel

    Item {
        width: 400
        height: mainCol.implicitHeight + 24

        ColumnLayout {
            id: mainCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 12
            }
            spacing: 14

            // ── HEADER ──
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Network"
                    font.weight: Font.Bold
                    color: Colors.foreground || "white"
                    font.pixelSize: 14
                    Layout.fillWidth: true
                }

                // Przycisk Odśwież (ikonka obracania)
                Text {
                    text: "⟳"
                    color: refreshArea.containsMouse ? Colors.foreground : (Colors.inactive || "#888888")
                    font.pixelSize: 18
                    Layout.alignment: Qt.AlignVCenter

                    MouseArea {
                        id: refreshArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Services.Wifi.rescanWifi()
                    }

                    Behavior on color { ColorAnimation { duration: 100 } }
                }

                // Switch Włącz/Wyłącz WiFi (Styl iOS/macOS)
                Rectangle {
                    width: 36
                    height: 20
                    radius: 10
                    color: Services.Wifi.wifiEnabled ? (Colors.green || "#34c759") : (Colors.inactive || "#3e3e3e")
                    Layout.alignment: Qt.AlignVCenter

                    Rectangle {
                        x: Services.Wifi.wifiEnabled ? 17 : 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        radius: 8
                        color: "white"

                        Behavior on x {
                            NumberAnimation {
                                duration: 150
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Services.Wifi.toggleWifi()
                    }
                }
            }

            // ── SEKCJE Z SIECIAMI ──
            Loader {
                Layout.fillWidth: true
                source: "ConnectedWifi.qml"
            }

            Loader {
                Layout.fillWidth: true
                source: "AvaliableNetworks.qml"
            }
        }
    }
}
