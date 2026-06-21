import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Networking
import qs.services as Services
import qs.theme

WrapperItem {
    id: root
    visible: Services.Wifi.wifiModel.length > 0
    implicitHeight: visible ? contentColumn.implicitHeight : 0

    ColumnLayout {
        id: contentColumn
        anchors.fill: parent
        spacing: 8

        Text {
            text: "Available Networks"
            color: Colors.foreground || "white"
            font.weight: Font.Bold
            font.pixelSize: 12
            Layout.fillWidth: true
        }

        Repeater {
            model: Services.Wifi.wifiModel

            delegate: Item {
                id: listItem
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredHeight: 30

                property bool isConnected: listItem.modelData.connectionState === ConnectionState.Connected

                RowLayout {
                    anchors.fill: parent
                    spacing: 10

                    // ── ZIELONA KROPKA (MAX NA LEWO) ──
                    Rectangle {
                        width: 5
                        height: 5
                        radius: 2.5
                        color: Colors.green || "#34c759"
                        opacity: listItem.isConnected ? 1.0 : 0.0
                        Layout.alignment: Qt.AlignVCenter
                        
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                    }

                    // Ikona zasięgu
                    Rectangle {
                        width: 22
                        height: 22
                        color: Qt.rgba(1, 1, 1, 0.06)
                        radius: 11
                        Layout.alignment: Qt.AlignVCenter

                        Text {
                            anchors.centerIn: parent
                            text: ["▂", "▄", "▆", "█"][Math.min(3, Math.floor(listItem.modelData.signalStrength * 4))]
                            color: Colors.foreground || "white"
                            font.pixelSize: 9
                        }
                    }

                    // Nazwa sieci (SSID)
                    Text {
                        text: listItem.modelData.ssid || "Unknown Network"
                        color: Colors.foreground || "white"
                        font.pixelSize: 13
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                    }

                    // Kłódka bezpieczeństwa
                    Image {
                        source: Quickshell.shellDir + "/icons/lock-fill.svg"
                        sourceSize: Qt.size(12, 12)
                        visible: listItem.modelData.security !== WifiSecurityType.None
                        Layout.alignment: Qt.AlignVCenter
                        opacity: 0.6
                    }

                    // Przycisk Połącz / Połączono
                    Rectangle {
                        width: 75
                        height: 22
                        radius: 6
                        color: connectArea.pressed ? Qt.rgba(1, 1, 1, 0.15) : connectArea.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(1, 1, 1, 0.05)
                        Layout.alignment: Qt.AlignVCenter

                        Text {
                            anchors.centerIn: parent
                            text: listItem.isConnected ? "Connected" : "Connect"
                            color: listItem.isConnected ? (Colors.green || "#34c759") : (Colors.foreground || "white")
                            font.pixelSize: 11
                            font.weight: Font.Medium
                        }

                        MouseArea {
                            id: connectArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (listItem.modelData.security === WifiSecurityType.None) {
                                    listItem.modelData.connect();
                                } else {
                                    listItem.modelData.connectWithPsk("");
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
