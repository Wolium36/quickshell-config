import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.theme

WrapperItem {
    height: 25
    width: 150

    Rectangle {
        width: parent.width
        height: 25
        color: "transparent"   // domyślny kolor
        radius: 5

        Row {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 5
            spacing: 5

            Image {
                anchors.verticalCenter: parent.verticalCenter
                source: Quickshell.shellDir + "/icons/power.svg"

                sourceSize.width: 16
                sourceSize.height: 16
            }

            Text {
                text: "Power Off"
                color: "white"
                font.pixelSize: 13
                font.weight: 500
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: parent.color = Colors.hover
            onExited: parent.color = "transparent"

            onClicked: {
                console.info(proc.exec(["systemctl", "poweroff"]));
            }
        }

        Process {
            id: proc
        }
    }
}
