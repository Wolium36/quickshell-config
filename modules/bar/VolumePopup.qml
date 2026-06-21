import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.UPower
import qs.services as Services
import qs.widgets

CustomPopup {
    id: topLevel

    WrapperItem {
        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter

            color: "#FFFFFF"

            text: "Volume: " + Math.round(Services.AudioService.volume * 100) + "%"
        }
    }
}
