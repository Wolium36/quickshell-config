import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.widgets
import qs.services as Services

CustomPopup {
    id: topLevel

    Text {
        color: "#FFFFFF"
        anchors.centerIn: parent
        text: Services.Wifi.ethernetConnected ? "ETH · " + Services.Wifi.ethernetSpeed : Services.Wifi.ssid
    }
}
