import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.services as Services
import qs.widgets
import qs.settings

BarIcon {
    id: barButton
    property real percentage: Services.Backlight.percentage
    icon: "brightness-high-fill.svg"
    
    BacklightPanel {
        id: backlightPanel
        hoverTarget: clickArea
        panelVisible: barButton.panel
    }

    BacklightPopup {
        id: volumePopup
        hoverTarget: clickArea
        panelVisible: barButton.panel
    }

    BacklightOsd {
        id: volumeOsd
        hoverTarget: clickArea
        panelVisible: barButton.panel
    }
}
