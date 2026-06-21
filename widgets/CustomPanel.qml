import QtQuick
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

    active: panelVisible
    component: PanelWindow {
        id: popupWindow
        color: "transparent"
        implicitWidth: root.contentItem.width
        implicitHeight: root.contentItem.height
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

        // ── 1. ZEWNĘTRZNY BORDER (Ciemny, bardzo subtelny i półprzezroczysty - Sequoia Style) ──
        Rectangle {
            color: Colors.behind
            implicitWidth: root.contentItem.width + root.popupBackgroundMargin * 2
            implicitHeight: root.contentItem.height + root.popupBackgroundMargin * 2
            
            // W Sequoia zewnętrzny obrys to 1px ciemnego, rozmytego koloru
            border.color: Colors.borderPrimary
            border.width: 1
            radius: 5 // Niezmieniony, dokładnie tak jak chciałeś

            // ── 2. WEWNĘTRZNY BORDER (Jasny "refleks" dający efekt głębi macOS) ──
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1 // Wsuwamy o 1px, żeby nie pokryć zewnętrznego bordera
                color: "transparent"
                
                // Delikatna, jasna linia (0.12 opacity), która tworzy podwójny border
                border.color: Colors.borderSecondary
                border.width: 1
                radius: 4 // Idealnie dopasowane matematycznie do wcięcia 1px (5 - 1)

                // ── 3. TŁO I ZAWARTOŚĆ (Oryginalny popupBackground) ──
                Rectangle {
                    id: popupBackground
                    anchors {
                        fill: parent
                        // Dodatkowe wcięcie o 1px, aby treść nie nachodziła na wewnętrzną ramkę
                        leftMargin: root.popupBackgroundMargin + 1
                        rightMargin: root.popupBackgroundMargin + 1
                        topMargin: root.popupBackgroundMargin + 1
                        bottomMargin: root.popupBackgroundMargin + 1
                    }
                    color: Colors.background
                    radius: 3 // Dopasowane do głębszego zagnieżdżenia
                    children: [root.contentItem]
                }
            }
        }
    }
}
