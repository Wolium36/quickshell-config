import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Hyprland
import qs.theme

WrapperItem {
    anchors.centerIn: parent

    width: (Hyprland.workspaces.length - 1) * 22 + 45
    height: 21

    Row {
        anchors.centerIn: parent
        spacing: 4

        Repeater {
            model: Hyprland.workspaces

            Rectangle {
                id: ws
                height: 21
                radius: 5

                width: 21
                color: modelData.active ? Colors.foreground : "transparent"

                Behavior on width {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on color {
                    ColorAnimation {
                        duration: 150
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: modelData.id
                    font.pixelSize: 13
                    color: modelData.active ? "#000" : Colors.foreground
                    font.weight: 500

                    opacity: modelData.active ? 1 : 0.6

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 150
                        }
                    }
                }
            }
        }
    }
}
