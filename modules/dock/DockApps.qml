import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import Quickshell.Widgets

WrapperItem {
    id: app
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenter: parent.horizontalCenter
    implicitWidth: appModel.length * 64 + 1 * (appModel.length - 1)
    implicitHeight: 64

    Loader {
        anchors.verticalCenter: parent.verticalCenter
        source: "DockAppItem.qml"
    }
}
