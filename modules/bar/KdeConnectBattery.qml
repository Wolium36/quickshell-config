import Quickshell
import QtQuick
import qs.theme

Item {
    id: root

    anchors.verticalCenter: parent.verticalCenter
    anchors.right: parent.right

    property int battery: 0
    property bool charging: false

    width: bodyWidth + tipWidth
    height: 13

    function batteryColor(pct, chg) {
        if (chg)
            return Colors.green;
        if (pct <= 15)
            return Colors.red;
        if (pct <= 25)
            return Colors.yellow;
        return Colors.foreground;
    }

    property int bodyWidth: 22
    property int tipWidth: 2
    property real fillWidth: (bodyWidth + tipWidth) * battery / 100

    Row {
        spacing: 1
        anchors.centerIn: parent

        // Body
        Rectangle {
            width: bodyWidth
            height: 13
            radius: 3
            color: Colors.inactive

            // Fill
            Rectangle {
                anchors.left: parent.left
                width: Math.min(fillWidth, bodyWidth)
                height: parent.height
                radius: 3
                color: root.batteryColor(root.battery, root.charging)
                Behavior on width {
                    NumberAnimation {
                        duration: 600
                        easing.type: Easing.OutSine
                    }
                }

                Behavior on color {
                    ColorAnimation {
                        duration: 300
                    }
                }
            }

            // Text
            Row {
                anchors.centerIn: parent
                spacing: -1

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#151515"
                    font.weight: Font.Medium
                    font.pixelSize: 11
                    text: root.battery
                }

                Image {
                    anchors.verticalCenter: parent.verticalCenter
                    source: root.charging ? Quickshell.shellDir + "/icons/lighnting.svg" : ""
                    sourceSize.width: 8
                    sourceSize.height: 8
                }
            }
        }

        // Tip
        Rectangle {
            width: tipWidth
            height: 8
            anchors.verticalCenter: parent.verticalCenter
            radius: 2
            color: Colors.inactive

            Rectangle {
                anchors.left: parent.left
                width: Math.max(0, fillWidth - bodyWidth)
                height: parent.height
                radius: 2
                color: root.batteryColor(root.battery, root.charging)
                Behavior on color {
                    ColorAnimation {
                        duration: 300
                    }
                }
            }
        }
    }
}
