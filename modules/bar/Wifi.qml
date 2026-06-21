import Quickshell
import Quickshell.Widgets
import QtQuick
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
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        sourceSize.width: 20
        sourceSize.height: 20
        source: Services.Wifi.icon  // ← już zawiera pełną ścieżkę z Quickshell.shellDir

        MouseArea {
            id: root
            anchors.fill: parent
            hoverEnabled: true
            property bool panel: false
            onClicked: panel = !panel

            cursorShape: Qt.PointingHandCursor

            WifiPopup {
                id: wifiPopup
                hoverTarget: root
                panelVisible: root.panel
            }

            WifiPanel {
                id: wifiPanel
                hoverTarget: root
                panelVisible: root.panel
            }
        }
    }
}
