import Quickshell
import Quickshell.Io
import QtQuick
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

    property real percentage: Services.Backlight.percentage  // 0.0 – 1.0
    
    Image {
        id: icon
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter

        source: Quickshell.shellDir + "/icons/brightness-high-fill.svg"
        sourceSize.width: 19
        sourceSize.height: 19
        
        MouseArea {
            id: root
            anchors.fill: parent

            property bool panel: false

            hoverEnabled: true
            onClicked: panel = !panel

            cursorShape: Qt.PointingHandCursor

            BacklightPanel {
                id: backlightPanel
                hoverTarget: root
                panelVisible: root.panel
            }

            BacklightPopup {
                id: volumePopup
                hoverTarget: root
                panelVisible: root.panel
            }

            BacklightOsd{
                id: volumeOsd
                panelVisible: root.panel
            }
        }
    }
}
