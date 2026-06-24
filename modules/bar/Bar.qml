import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import qs.theme

PanelWindow {
    id: topbar

    anchors {
        top: true
        left: true
        right: true
    }

    implicitWidth: Screen.width
    implicitHeight: 28
    WlrLayershell.layer: WlrLayershell.Top
    color: "transparent"

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        implicitWidth: Screen.width
        implicitHeight: 24
        color: "transparent"
    

        Row {
            id: left
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 5
            spacing: 5

            Loader { source: "Wifi.qml" }
            Loader { source: "Bluetooth.qml" }
            Loader { source: "Volume.qml" }
            Loader { source: "Notification.qml" }
            Loader { source: "Backlight.qml" }
            Loader { source: "KdeConnect.qml" }

            // Loader { source: "CpuSpeed.qml" }
            // Loader { source: "Temperature.qml" }
            // Loader { source: "Cpu.qml" }
        }

        Row {
            id: center
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 5

            Loader { source: "Workspaces2.qml" }
        }

        Row {
            id: right
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 5
            spacing: 5


            Loader { source: "Date.qml" }
            Loader { source: "Battery.qml" }
            Loader { source: "ControlPanel.qml" }
        }
    }
}
