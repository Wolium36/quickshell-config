import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Io
import qs.widgets
import qs.settings

BarIcon {
    id: barButton
    icon: "linux.svg"
    
    ControlPanel {
        id: controlPanel
        hoverTarget: clickArea
        panelVisible: panel
    }
}
