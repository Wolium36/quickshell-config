import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.services as Services
import qs.theme

Item {
    id: root
    implicitWidth: bodyWidth + tipWidth + 1
    implicitHeight: 15

    property real percentage: 0

    property int bodyWidth: 20
    property int tipWidth: 2
    property real totalWidth: bodyWidth + tipWidth
    property real fillWidth: totalWidth * percentage / 100
    
    property real bodyHeight: 12
    property real tipHeight: bodyHeight / 2

    Row {
        spacing: 1
        anchors.centerIn: parent 
        Rectangle {
            width: root.bodyWidth
            height: bodyHeight
            radius: 3
            color: Colors.battery

            Rectangle {
                anchors.left: parent.left
                width: Math.min(root.fillWidth, root.bodyWidth)
                height: parent.height
                radius: 3
                color: Services.BatteryService.batteryColor
            }
        }

        // Końcówka baterii
        Rectangle {
            width: root.tipWidth
            height: root.tipHeight
            radius: 1
            color: Colors.battery
            anchors.verticalCenter: parent.verticalCenter // Wyrównanie do środka, zamiast twardego topMargin

            Rectangle {
                anchors.left: parent.left
                width: Math.max(0, root.fillWidth - root.bodyWidth)
                height: parent.height
                radius: 1
                color: Services.BatteryService.batteryColor
            }
        }
    }
}
