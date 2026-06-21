import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services as Services
import qs.theme

Rectangle {
    height: 23
    width: 35
    radius: 5
    color: root.panel ? Colors.active : "transparent"
    
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenter: parent.horizontalCenter
    
    Image {
        id: icon
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        source: Quickshell.shellDir + Services.AudioService.icon
        sourceSize.width: 24
        sourceSize.height: 24
        
        MouseArea {
            id: root
            anchors.fill: parent

            property bool panel: false

            hoverEnabled: true
            onClicked: panel = !panel

            cursorShape: Qt.PointingHandCursor

            VolumePanel {
                id: volumePanel
                hoverTarget: root
                panelVisible: root.panel
            }

            VolumePopup {
                id: volumePopup
                hoverTarget: root
                panelVisible: root.panel
            }

            VolumeOsd{
                id: volumeOsd
                panelVisible: root.panel
            }
        }
    }
}

