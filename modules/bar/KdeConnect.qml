import Quickshell
import Quickshell.Widgets
import Quickshell.Services.UPower
import QtQuick
import Quickshell.Io
import qs.widgets
import qs.settings

BarIcon {
    id: barButton
    icon: "phone.svg"

    KdeConnectPanel {
        id: kdeConnectPanel
        hoverTarget: clickArea
        panelVisible: panel
    }
}
