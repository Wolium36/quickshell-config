import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Io
import qs.widgets
import qs.settings

BarIcon {
    id: barButton
    icon: "notification.svg"
        
    NotificationPanel {
        id: notificationPanel
        hoverTarget: clickArea
        panelVisible: panel
    }
}
