import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.settings

Rectangle {
    id: root
    height: 22
    width: 35
    radius: 5
    
    color: panel ? Colors.active : "transparent"
    border.color: panel ? "#30ffffff" : "transparent"
    border.width: 1

    property alias container: container
    property alias clickArea: clickArea
    property bool panel: false 
    property string icon: ""

    default property alias contentItem: container.data

    Item {
        id: container
        height: 20
        width: 20
        anchors.centerIn: parent

        IconImage {
            anchors.fill: parent
            source: icon ? ("file://" + Quickshell.shellDir + "/icons/" + icon) : ""
            asynchronous: true
            mipmap: true
        }
    }

    MouseArea {
        id: clickArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.panel = !root.panel 
    }
}
