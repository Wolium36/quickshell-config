import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Hyprland
import qs.theme

WrapperItem {

    width: (Hyprland.workspaces.length - 1) * 22 + 45
    height: 20

    function toRoman(num) {
        const vals = [10, 9, 5, 4, 1];
        const syms = ["X", "IX", "V", "IV", "I"];
        let result = "";
        for (let i = 0; i < vals.length; i++) {
            while (num >= vals[i]) {
                result += syms[i];
                num -= vals[i];
            }
        }
        return result;
    }

    Row {
        anchors.centerIn: parent
        spacing: 4

        Repeater {
            model: Hyprland.workspaces

            Rectangle {
                id: ws
                height: 20
                width: 20
                radius: 10

                color: "transparent"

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
                    text: toRoman(modelData.id)
                    font.pixelSize: 15
                    color: modelData.active ? Colors.foreground : Colors.inactive
                    font.weight: 500

                    Behavior on color {
                        ColorAnimation {
                            duration: 150
                        }
                    }
                }
            }
        }
    }
}
