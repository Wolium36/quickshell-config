import Quickshell
import Quickshell.Widgets
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.settings

Rectangle {
    id: root
    height: 23

    width: 35 
    radius: 5
    color: mouse.panel ? Colors.active : "transparent"

    Layout.preferredWidth: width
    Layout.alignment: Qt.AlignVCenter
    Layout.leftMargin: -4
    Layout.rightMargin: -4

    Image {
        anchors.centerIn: parent
        source: Quickshell.shellDir + "/icons/bluetooth.svg"
        
        sourceSize.width: 20
        sourceSize.height: 20
        
        MouseArea {
            id: mouse
            anchors.fill: parent
            
            property bool panel: false
            hoverEnabled: true
            onClicked: panel = !panel

            cursorShape: Qt.PointingHandCursor

            BluetoothPanel {
                id: bluetoothPanel
                hoverTarget: root
                panelVisible: mouse.panel 
            }
        }
    }
}
