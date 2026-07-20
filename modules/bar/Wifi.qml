import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.widgets
import qs.services as Services
import qs.settings

BarIcon {
    id: barButton
    icon: Services.Wifi.icon


    WifiPopup {
        id: wifiPopup
        hoverTarget: clickArea
        panelVisible: panel
    }

    WifiPanel {
        id: wifiPanel
        hoverTarget: clickArea
        panelVisible: panel
    }
}
