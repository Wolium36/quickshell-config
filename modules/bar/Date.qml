import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import QtQuick
import qs.theme

WrapperItem {
    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    MouseArea {
        id: root
        implicitWidth: dateRow.implicitWidth + 16
        implicitHeight: 24
        property bool panel: false
        cursorShape: Qt.PointingHandCursor
        onClicked: panel = !panel

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: root.panel ? Colors.active : "transparent"
            Behavior on color { ColorAnimation { duration: 100 } }

            Row {
                id: dateRow
                anchors.centerIn: parent
                spacing: 6

                Image {
                    anchors.verticalCenter: parent.verticalCenter
                    source: Quickshell.shellDir + "/icons/calendar.svg"
                    sourceSize.width: 20
                    sourceSize.height: 20
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Qt.formatDateTime(clock.date, "MMM dd ddd hh:mm")
                    font.pixelSize: 13
                    font.weight: 500
                    color: "#ffffff"
                }
            }
        }

        DatePanel {
            hoverTarget: root
            panelVisible: root.panel
        }
    }
}
