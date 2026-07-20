import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.widgets
import qs.services as Services
import qs.settings

CustomPopup {
    id: topLevel

    Text {
        text: Services.Wifi.ethernetConnected ? Services.Wifi.ethernetIface + " · " + Services.Wifi.ethernetSpeed : Services.Wifi.ssid
        color: Colors.foreground
        font.pixelSize: 11
    }
}
