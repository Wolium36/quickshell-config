import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.settings

PanelWindow {
    id: topbar

    anchors {
        top: true
        left: true
        right: true
    }
 
    implicitWidth: Screen.width
    implicitHeight: 26
    WlrLayershell.layer: WlrLayershell.Top
    color: "transparent"
    
    RowLayout {
        id: left
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.leftMargin: 5
        spacing: 5

        Loader { source: "Wifi.qml" }
        //Loader { source: "Bluetooth.qml" }
        Loader { source: "Volume.qml" }
        Loader { source: "Notification.qml" }
        Loader { source: "Backlight.qml" }
        Loader { source: "KdeConnect.qml" }
    }

    RowLayout {
        id: center
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 5

        Loader { source: "Workspaces.qml" }
    }

    RowLayout {
        id: right
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.rightMargin: 5
        spacing: 5

        Loader { source: "Date.qml" }
        //Loader { source: "Battery.qml" }
        Loader { source: "Control.qml" }
    }
}
