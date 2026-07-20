import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import qs.settings

LazyLoader {
    id: root
    property Item hoverTarget
    default property Item contentItem
    property real popupBackgroundMargin: 0
    property bool panelVisible
    readonly property real padding: 8

    active: hoverTarget && (hoverTarget.containsMouse ? true : false) && !panelVisible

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
            top: 29
        }

        exclusionMode: ExclusionMode.Ignore
        exclusiveZone: 0

        Rectangle {
            anchors.fill: parent
            color: Colors.behind
            radius: Config.radius
            border.color: Colors.borderPrimary
            border.width: 1

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                color: "transparent"
                radius: Config.radius - 1
                border.color: Colors.borderSecondary
                border.width: 1

                Rectangle {
                    id: popupBackground
                    anchors.fill: parent
                    anchors.margins: 1 
                    color: Colors.background
                    radius: Config.radius - 2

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
