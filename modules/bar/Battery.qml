import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.UPower
import QtQuick
import qs.services as Services
import qs.settings

Rectangle {
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenter: parent.horizontalCenter
    width: 45
    height: 23
    radius: 5

    color: root.panel ? Colors.active : "transparent"

    property int bodyWidth: 26
    property int tipWidth: 3
    property real totalWidth: bodyWidth + tipWidth
    property real fillWidth: totalWidth * Services.BatteryService.percentage / 100

    Row {
        spacing: 1
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter

        Rectangle {
            width: bodyWidth
            height: 15
            radius: 3
            color: Colors.battery

            Rectangle {
                anchors.left: parent.left
                width: Math.min(fillWidth, bodyWidth)
                height: parent.height
                radius: 3
                color: Services.BatteryService.batteryColor
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: Services.BatteryService.percentage == 100 ? parent.left : parent.left
                anchors.leftMargin: Services.BatteryService.percentage == 100 ? 2 : Services.BatteryService.percentage < 10 ? 9.5 : 6
                spacing: 1

                Text {
                    color: "#151515"
                    font.weight: 500
                    font.pixelSize: 12
                    text: Services.BatteryService.percentage
                }

                Text {
                    anchors.top: parent.top
                    anchors.topMargin: 2.2
                    color: "#151515"
                    font.weight: 100
                    font.pixelSize: 9
                    text: Services.BatteryService.isCharging == 1 ? "" : ""
                }
            }
        }

        Rectangle {
            width: tipWidth
            height: 7
            anchors.verticalCenter: parent.verticalCenter
            radius: 2
            color: Colors.battery

            Rectangle {
                anchors.left: parent.left
                width: Math.max(0, fillWidth - bodyWidth)
                height: parent.height
                radius: 2
                color: Services.BatteryService.batteryColor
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
    }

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
