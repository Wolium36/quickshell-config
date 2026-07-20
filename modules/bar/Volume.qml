import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.widgets
import qs.services as Services
import qs.settings

BarIcon {
    id: barButtonr
    icon: Services.AudioService.icon

    VolumePanel {
        id: volumePanel
        hoverTarget: clickArea
        panelVisible: panel
    }

    VolumePopup {
        id: volumePopup
        hoverTarget: clickArea
        panelVisible: panel
    }

    VolumeOsd{
        id: volumeOsd
        hoverTarget: clickArea
        panelVisible: panel
    }
}

