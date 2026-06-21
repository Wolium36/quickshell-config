import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import Quickshell.Widgets
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.services as Services

PanelWindow {
    id: osd
    WlrLayershell.namespace: "popups"

    anchors {
        top: true
        left: true
        right: true
    }

    implicitWidth: Screen.width
    implicitHeight: 0
    color: "red"

    property bool volumeOsd: false
    property bool backlightOsd: false

    // Loader {
    //     anchors.verticalCenter: parent.verticalCenter
    //     source: "Backlight.qml"
    // }
    Loader {
        anchors.verticalCenter: parent.verticalCenter
        source: "Volume.qml"
    }

    // Loader {
    //     anchors.verticalCenter: parent.verticalCenter
    //     source: "CapsLock.qml"
    // }
}
