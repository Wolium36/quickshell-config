import Quickshell
import Quickshell.Widgets
import Quickshell.Services.UPower
import QtQuick
import Quickshell.Io

WrapperItem{
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenter: parent.horizontalCenter

    Text {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 2
        color: "white"
        
        text: ""
        font.pixelSize: 18
        
        MouseArea{
            id: root
            anchors.fill: parent

            property bool panel: false

            hoverEnabled: true
            onClicked: panel = !panel  

            cursorShape: Qt.PointingHandCursor

            BluetoothPanel {
                id: bluetoothPanel
                hoverTarget: root
                panelVisible: root.panel
            }
        }
    }
}
