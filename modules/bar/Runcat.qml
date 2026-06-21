import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services as Services

WrapperItem {
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenter: parent.horizontalCenter

    AnimatedImage {
        anchors.verticalCenter: parent.verticalCenter
        source: Quickshell.shellDir + "/icons/runcat.gif"
        sourceSize.width: 29
        sourceSize.height: 29
        mirror: true
        speed: 1
    }
}
