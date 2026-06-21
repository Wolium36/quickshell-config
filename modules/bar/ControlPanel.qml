import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Io
import qs.theme

Rectangle {
    height: 23
    width: 35
    radius: 5
    color: root.panel ? Colors.active : "transparent"
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenter: parent.horizontalCenter

    Image {
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        source: Quickshell.shellDir + "/icons/linux.svg"
        sourceSize.width: 24
        sourceSize.height: 24

        MouseArea {
            id: root
            anchors.fill: parent
            property bool panel: false
            onClicked: panel = !panel
            cursorShape: Qt.PointingHandCursor

            Panel {
                id: controlPanel
                hoverTarget: root
                panelVisible: root.panel
            }
        }
    }
}
