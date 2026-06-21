import Quickshell
import Quickshell.Widgets
import Quickshell.Services.UPower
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
        source: Quickshell.shellDir + "/icons/phone.svg"
        sourceSize.width: 19
        sourceSize.height: 19
        
        MouseArea {
            id: root
            anchors.fill: parent
            
            property bool panel: false
            hoverEnabled: true
            onClicked: panel = !panel

            cursorShape: Qt.PointingHandCursor

            KdeConnectPanel {
                id: kdeConnectPanel
                hoverTarget: root
                panelVisible: root.panel
            }
        }
    }
}
