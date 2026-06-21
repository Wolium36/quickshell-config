import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Networking
import qs.services as Services
import qs.theme

WrapperItem {
    visible: Services.Wifi.ssid !== "No Connection" || Services.Wifi.ethernetConnected
    implicitHeight: visible ? activeCol.implicitHeight : 0

    ColumnLayout {
        id: activeCol
        anchors.fill: parent
        spacing: 10

        // ── SEKCJA WI-FI ──
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6
            visible: Services.Wifi.ssid !== "No Connection"

            Text {
                text: "WiFi"
                color: Colors.foreground || "white"
                font.weight: Font.Bold
                font.pixelSize: 12
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                // Zielona kropka na lewo

                Rectangle {
                    width: 22
                    height: 22
                    color: Qt.rgba(1, 1, 1, 0.06)
                    radius: 11
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        anchors.centerIn: parent
                        text: "⬡"
                        color: Colors.green || "#34c759"
                        font.pixelSize: 12
                    }
                }

                Text {
                    text: Services.Wifi.ssid
                    color: Colors.foreground || "white"
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    text: Services.Wifi.networkStrength + "%"
                    color: Colors.inactive || "#888888"
                    font.pixelSize: 11
                    Layout.alignment: Qt.AlignVCenter
                }

                Rectangle {
                    width: 5
                    height: 5
                    radius: 2.5
                    color: Colors.green || "#34c759"
                    Layout.alignment: Qt.AlignVCenter
                }
                // Przycisk rozłączenia WiFi
                Rectangle {
                    width: 80
                    height: 22
                    radius: 6
                    color: disconnectWifiArea.pressed ? Qt.rgba(1, 0, 0, 0.2) : disconnectWifiArea.containsMouse ? Qt.rgba(1, 0, 0, 0.1) : Qt.rgba(1, 1, 1, 0.05)
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        anchors.centerIn: parent
                        text: "Disconnect"
                        color: disconnectWifiArea.containsMouse ? "#ff453a" : (Colors.foreground || "white")
                        font.pixelSize: 11
                    }

                    MouseArea {
                        id: disconnectWifiArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (Services.Wifi.wifiDevice)
                                Services.Wifi.wifiDevice.disconnectFrom();
                        }
                    }
                }
            }
        }

        // ── SEKCJA ETHERNET ──
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6
            visible: Services.Wifi.ethernetConnected

            Text {
                text: "Ethernet"
                color: Colors.foreground || "white"
                font.weight: Font.Bold
                font.pixelSize: 12
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    width: 22
                    height: 22
                    color: Qt.rgba(1, 1, 1, 0.06)
                    radius: 11
                    Layout.alignment: Qt.AlignVCenter

                    Image {
                        anchors.centerIn: parent
                        sourceSize: Qt.size(12, 12)
                        source: Services.Wifi.icon
                    }
                }

                Text {
                    text: Services.Wifi.ethernetIface || "Wired"
                    color: Colors.foreground || "white"
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    Layout.alignment: Qt.AlignVCenter
                    Layout.fillWidth: true
                }

                Rectangle {
                    width: 5
                    height: 5
                    radius: 2.5
                    color: Colors.green || "#34c759"
                    Layout.alignment: Qt.AlignVCenter
                }

                // Przycisk rozłączenia Ethernet
                Rectangle {
                    width: 80
                    height: 22
                    radius: 6
                    color: disconnectEthArea.pressed ? Qt.rgba(1, 0, 0, 0.2) : disconnectEthArea.containsMouse ? Qt.rgba(1, 0, 0, 0.1) : Qt.rgba(1, 1, 1, 0.05)
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        anchors.centerIn: parent
                        text: "Disconnect"
                        color: disconnectEthArea.containsMouse ? "#ff453a" : (Colors.foreground || "white")
                        font.pixelSize: 11
                    }

                    MouseArea {
                        id: disconnectEthArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (Services.Wifi.wiredDevice)
                                Services.Wifi.wiredDevice.disconnectFrom();
                        }
                    }
                }
            }
        }
    }
}
