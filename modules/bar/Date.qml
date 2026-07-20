import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import QtQuick
import qs.settings

WrapperItem {
    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    MouseArea {
        id: root
        implicitWidth: dateRow.implicitWidth + 16
        implicitHeight: 22
        property bool panel: false
        cursorShape: Qt.PointingHandCursor
        onClicked: panel = !panel

        Rectangle {
            anchors.fill: parent
            radius: 5
            color: root.panel ? Colors.active : "transparent"
            border.width: 1
            border.color: root.panel ? "#30ffffff" : "transparent"

            Row {
                id: dateRow
                anchors.centerIn: parent
                spacing: 5


                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Qt.formatDateTime(clock.date, "MMM dd ddd hh:mm")
                    font.pixelSize: 13
                    font.weight: 100
                    color: Colors.foreground
                }
            }
        }

        DatePanel {
            hoverTarget: root
            panelVisible: root.panel
        }
    }
}
