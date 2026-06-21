import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import QtQuick
import qs.theme
import qs.services as Services

WrapperItem{
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenter: parent.horizontalCenter

    Row{
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6
        
        Image{
            id: icon
            anchors.verticalCenter: parent.verticalCenter
            source: Quickshell.shellDir + "/icons/speedometer.svg"
            sourceSize.width: 19
            sourceSize.height: 19
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: 17
            radius: 10
            color: Colors.inactive

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: parent.height * Services.SystemUsage.cpuFreqPerc
                radius: 10
                color: Colors.active
            }
        }
    }

}
