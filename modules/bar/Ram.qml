import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import QtQuick
import qs.services as Services
import qs.theme

WrapperItem{
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenter: parent.horizontalCenter

    Row{
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 5
        
        Image{
            id: icon
            anchors.verticalCenter: parent.verticalCenter
            source: Quickshell.shellDir + "/icons/ram.svg"
            sourceSize.width: 20
            sourceSize.height: 20
        }

        Rectangle{
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: 17
            radius: 10
            color: Colors.inactive
        
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: parent.height * Services.SystemUsage.memPerc
                radius: 10
                color: Colors.active
            }
        } 
    }
}
