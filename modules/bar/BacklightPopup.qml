import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.UPower
import qs.services as Services
import qs.widgets
import qs.settings

CustomPopup {
    id: topLevel

    Text {
        text: "Backlight: " + Math.round(percentage * 100) + "%"
        color: Colors.foreground
        font.pixelSize: 11
    }
}
