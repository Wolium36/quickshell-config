import Quickshell
import Quickshell.Widgets
import Quickshell.Services.UPower
import QtQuick
import Quickshell.Io
import qs.theme

WrapperItem {
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenter: parent.horizontalCenter
    implicitWidth: 30
    implicitHeight: 30

    property bool haveBattery: UPower.displayDevice.isLaptopBattery
    property string icon: UPower.displayDevice.iconName
    //property real percentage: Math.round(UPower.displayDevice.percentage * 100)
    property real percentage: 67
    property string isCharging: UPower.displayDevice.state
    property real energyCapacity: UPower.displayDevice.energyCapacity

    property string batteryColor: isCharging == 1 ? Colors.batteryCharging : percentage > 20 ? Colors.foreground : Colors.batteryLow

    property var profileNames: ({
            [UPower.PowerSave]: "Power Save",
            [UPower.Balanced]: "Balanced",
            [UPower.Performance]: "Performance"
        })

    property int bodyWidth: 26
    property int tipWidth: 3
    property real totalWidth: bodyWidth + tipWidth
    property real fillWidth: totalWidth * percentage / 100

    Item {
        anchors.verticalCenter: parent.verticalCenter

        Row {
            spacing: 1
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter

            Rectangle {
                width: bodyWidth
                height: 15
                radius: 3
                color: Colors.active

                Rectangle {
                    anchors.left: parent.left
                    width: Math.min(fillWidth, bodyWidth)
                    height: parent.height
                    radius: 3
                    color: batteryColor
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: percentage == 100 ? parent.left : parent.left
                    anchors.leftMargin: percentage == 100 ? 2 : percentage < 10 ? 9.5 : 6
                    spacing: 1

                    Text {
                        color: "#151515"
                        font.weight: 500
                        font.pixelSize: 12
                        text: percentage
                    }

                    Text {
                        anchors.top: parent.top
                        anchors.topMargin: 2.2
                        color: "#151515"
                        font.weight: 100
                        font.pixelSize: 9
                        text: isCharging == 1 ? "" : ""
                    }
                }
            }

            Rectangle {
                width: tipWidth
                height: 8
                anchors.top: parent.top
                anchors.topMargin: 3
                radius: 2
                color: Colors.active

                Rectangle {
                    anchors.left: parent.left
                    width: Math.max(0, fillWidth - bodyWidth)
                    height: parent.height
                    radius: 2
                    color: batteryColor
                }
            }
        }

        MouseArea {
            id: root
            anchors.fill: parent

            property bool panel: false

            hoverEnabled: true
            onClicked: panel = !panel

            cursorShape: Qt.PointingHandCursor
            
            BatteryPopup {
                id: batteryPopup
                hoverTarget: root
                panelVisible: root.panel
            }

            BatteryPanel {
                id: batteryPanel
                hoverTarget: root
                panelVisible: root.panel
            }
        }
    }
}
