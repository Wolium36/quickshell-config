import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import qs.theme

LazyLoader {
    id: root
    property Item hoverTarget
    default property Item contentItem
    property real popupBackgroundMargin: 0
    property bool panelVisible
    property bool osdTriggered: false
    readonly property real padding: 10

    active:  osdTriggered && !panelVisible

    component: PanelWindow {
        id: popupWindow
        color: "transparent"
        implicitWidth: root.contentItem.width + padding * 2
        implicitHeight: root.contentItem.height + padding * 2

        mask: Region {
            item: popupBackground
        }

        anchors.left: true
        anchors.top: true
        WlrLayershell.namespace: "popups"
        margins {
            left: {
                if (!root.hoverTarget)
                    return 4;
                const p = root.hoverTarget.mapToItem(null, 0, 0);
                const ideal = p.x + root.hoverTarget.width / 2 - popupWindow.implicitWidth / 2;
                const maxLeft = Screen.width - popupWindow.implicitWidth - 4;
                return Math.max(4, Math.min(ideal, maxLeft));
            }
            top: 30
        }

        exclusionMode: ExclusionMode.Ignore
        exclusiveZone: 0

  // ── 1. ZEWNĘTRZNY BORDER (Ciemny, subtelny obrys Sequoia) ──
        Rectangle {
            anchors.fill: parent
            color: Colors.behind
            radius: 5
            border.color: Colors.borderPrimary
            border.width: 1

            // ── 2. WEWNĘTRZNY BORDER (Jasny "refleks" z macOS) ──
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1 // Wsunięcie o 1px, aby ukazać zewnętrzną krawędź
                color: "transparent"
                radius: 4 // Dopasowany promień (5 - 1)
                border.color: Colors.borderSecondary
                border.width: 1

                // ── 3. TŁO (Trzecia warstwa, oryginalny popupBackground) ──
                Rectangle {
                    id: popupBackground
                    anchors.fill: parent
                    anchors.margins: 1 // Wsunięcie o kolejny 1px pod refleks
                    color: Colors.background
                    radius: 3 // Dopasowany promień (4 - 1)

                    Item {
                        anchors.centerIn: parent
                        width: root.contentItem.width
                        height: root.contentItem.height
                        children: [root.contentItem]
                    }
                }
            }
        }
    }
}
