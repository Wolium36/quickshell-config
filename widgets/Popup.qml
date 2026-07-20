import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.settings

PanelWindow {
    id: popup

    property bool open: false
    property int popupWidth: 400
    property int popupHeight: 300
    property int yOffset: -370
    readonly property real centerY: (popup.screen ? popup.screen.height : 1080) / 2 + yOffset
    property alias content: contentItem.data

    WlrLayershell.layer: WlrLayershell.Top
    WlrLayershell.exclusiveZone: open ? -1 : 0
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    WlrLayershell.namespace: "popups"

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }

    visible: open
    color: "transparent"

    Item {
        anchors.fill: parent

        Rectangle {
            anchors.fill: parent
            color: "transparent"
            MouseArea {
                anchors.fill: parent
                onClicked: popup.open = false
            }
        }

        Rectangle {
            id: outerBorder
            color: Colors.behind
            width: popupWidth
            height: popupHeight
            radius: Config.radius
            border.color: Colors.borderPrimary
            border.width: 1

            x: (popup.screen ? popup.screen.width : 1920) / 2 - width / 2
            y: centerY

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1 
                color: "transparent"
                radius: Config.radius - 1
                border.color: Colors.borderSecondary
                border.width: 1

                Rectangle {
                    id: container
                    anchors.fill: parent
                    anchors.margins: 1
                    color: Colors.background
                    radius: Config.radius - 2

                    clip: true 
                    
                    Item {
                        id: contentItem
                        anchors.fill: parent
                    }
                }
            }
        }
    }
}
