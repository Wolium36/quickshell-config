import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services as Services

// Jedno wspólne okno (PanelWindow) dla WSZYSTKICH popupów powiadomień.
// Pozycjonowanie kart robi ColumnLayout - nie trzeba już ręcznie
// liczyć marginesów jak w starym podejściu ze Scope + Variants.
PanelWindow {
    id: root

    WlrLayershell.namespace: "popups"
    WlrLayershell.layer: WlrLayer.Overlay

    color: "transparent"

    anchors {
        top: true
        right: true
    }

    margins.top: 10
    margins.right: 10

    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight

    exclusiveZone: 0

    ColumnLayout {
        id: column
        width: 320
        spacing: 10

        Repeater {
            model: Services.NotificationService.popupNotifications

            delegate: NotificationCard {
                Layout.fillWidth: true
            }
        }
    }
}
