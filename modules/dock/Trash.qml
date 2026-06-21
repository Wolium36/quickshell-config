import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import Quickshell.Widgets
import Quickshell.Io

WrapperItem {
    anchors.verticalCenter: parent.verticalCenter
    id: root
    implicitHeight: 50
    implicitWidth: 50

    Image{
        source: "icons/user-trash.svg"
    }

}
