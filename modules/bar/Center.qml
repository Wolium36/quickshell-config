import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Io
import QtQuick.Effects

MouseArea {
    id: root
    width: 19
    height: 19

    implicitWidth: 19
    implicitHeight: 19

    property bool panel: false

    hoverEnabled: true

    acceptedButtons: Qt.LeftButton | Qt.RightButton

    onClicked: mouse => {
        if (mouse.button === Qt.LeftButton) {
            panel = !panel;
        }
    }

    Item {
        anchors.verticalCenter: parent.verticalCenter

        width: 19
        height: 19

        Image {
            id: icon
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            source: Quickshell.shellDir + "/icons/sliders.svg"
            sourceSize.width: 17
            sourceSize.height: 17
        }
    }

    CenterPanel {
        id: centerPanel
        hoverTarget: root
        panelVisible: panel
    }
}
