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
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6
            visible: Services.Wifi.ethernetConnected

            Text {
                text: "Ethernet"
                color: Colors.foreground
                font.weight: Font.Bold
                font.pixelSize: 12
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10


                Image {
                Layout.alignment: Qt.AlignVCenter
                    sourceSize: Qt.size(16, 16)
                    source: Services.Wifi.icon
                }

                Text {
                    text: Services.Wifi.ethernetIface || "Wired"
                    color: Colors.foreground
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    Layout.alignment: Qt.AlignVCenter
                    Layout.fillWidth: true
                }

                Rectangle {
                    width: 5
                    height: 5
                    radius: 2.5
                    color: Colors.green
                    Layout.alignment: Qt.AlignVCenter
                }

                Rectangle {
                    width: 80
                    height: 22
                    radius: 6
                    color: disconnectEthArea.pressed ? Qt.rgba(1, 0, 0, 0.2) : disconnectEthArea.containsMouse ? Qt.rgba(1, 0, 0, 0.1) : Qt.rgba(1, 1, 1, 0.05)
                    Layout.alignment: Qt.AlignVCenter

                    Text {
                        anchors.centerIn: parent
                        text: "Disconnect"
                        color: Colors.foreground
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
        
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6
            visible: Services.Wifi.ssid !== "No Connection"

            Text {
                text: "WiFi"
                color: Colors.foreground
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

                    Text {
                        anchors.centerIn: parent
                        text: "⬡"
                        color: Colors.green
                        font.pixelSize: 12
                    }
                }

                Text {
                    text: Services.Wifi.ssid
                    color: Colors.foreground
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    text: Services.Wifi.networkStrength + "%"
                    color: Colors.inactive
                    font.pixelSize: 11
                    Layout.alignment: Qt.AlignVCenter
                }

                Rectangle {
                    width: 5
                    height: 5
                    radius: 2.5
                    color: Colors.green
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
                        color: Colors.foreground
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
    }
}
