import Quickshell
import QtQuick
import QtQuick.Controls
import qs.theme

PanelWindow {
    id: topbar
    
    anchors{
        top: true
        left: true
        right: true
    }
    
    implicitWidth: 700 - 8
    implicitHeight: 38
    
    color: "transparent"
    
    Rectangle{
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 4
        implicitWidth: 700 - 8 
        implicitHeight: 38 - 4
        color: Colors.background

        radius: 5


        Row {
            id: center
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 15
            
            Loader {
                anchors.verticalCenter: parent.verticalCenter
                source: "Date.qml"
            }

            Loader {
                anchors.verticalCenter: parent.verticalCenter
                source: "BluetoothPanel.qml"
            }

            Loader {
                anchors.verticalCenter: parent.verticalCenter
                source: "Wifi.qml"
            }

            Loader {
                anchors.verticalCenter: parent.verticalCenter
                source: "ControlPanel.qml"
            }
        }
    }
}
