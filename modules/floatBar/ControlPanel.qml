import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Io


WrapperItem{
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenter: parent.horizontalCenter
            
    Image{
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        source: Quickshell.shellDir + "/icons/linux.svg"
        sourceSize.width: 24
        sourceSize.height: 24
    }
}
