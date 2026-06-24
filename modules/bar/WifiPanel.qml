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
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Network"
                    font.weight: Font.Bold
                    color: Colors.foreground
                    font.pixelSize: 14
                    Layout.fillWidth: true
                }

                Image{
                    Layout.alignment: Qt.AlignVCenter
                    source: Quickshell.shellDir + "/icons/refresh.svg"
                    opacity: refreshArea.containsMouse ?  1 : 0.4
                    sourceSize.width: 20
                    sourceSize.height: 20
                    
                    MouseArea {
                        id: refreshArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Services.Wifi.rescanWifi()
                    }

                    Behavior on opacity { NumberAnimation { duration: 100 } }
                }
                
                Rectangle {
                    width: 36
                    height: 20
                    radius: 10
                    color: Services.Wifi.wifiEnabled ? Colors.green : Colors.red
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

            Loader {
                Layout.fillWidth: true
                source: "ConnectedWifi.qml"
            }

            Loader {
                Layout.fillWidth: true
                visible: Services.Wifi.wifiModel.length > 0
                source: "AvaliableNetworks.qml"
            }
        }
    }
}
