import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme

PanelWindow {
    id: popup

    /* ===== PUBLIC API ===== */
    property bool open: false
    property int popupWidth: 400
    property int popupHeight: 300
    property int yOffset: -390
    readonly property real centerY: (popup.screen ? popup.screen.height : 1080) / 2 + yOffset
    property real blurRadius: 32
    property alias content: contentItem.data

    /* ===== LAYERSHELL ===== */
    WlrLayershell.layer: WlrLayershell.Top
    WlrLayershell.exclusiveZone: open ? -1 : 0
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    WlrLayershell.namespace: "popups"

    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }

    visible: open
    color: "transparent"

    /* ===== ROOT ITEM (do blura i kliku) ===== */
    Item {
        anchors.fill: parent

        // ===== Background do zamykania popup =====
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            MouseArea {
                anchors.fill: parent
                onClicked: popup.open = false
                // usuń propagateComposedEvents, nie jest potrzebne
            }
        }

        // ===== Popup content =====
   Rectangle {
            id: outerBorder
            color: Colors.behind
            width: popupWidth
            height: popupHeight
            radius: 5
            border.color: Colors.borderPrimary
            border.width: 1

            x: (popup.screen ? popup.screen.width : 1920) / 2 - width / 2
            y: centerY

            // ── 2. WEWNĘTRZNY BORDER (Jasny "refleks" z macOS) ──
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1 // Wsunięcie o 1px, aby ukazać zewnętrzną krawędź
                color: "transparent"
                radius: 4 // Dopasowany promień (5 - 1)
                border.color: Colors.borderSecondary
                border.width: 1

                // ── 3. TŁO I ZAWARTOŚĆ (Trzecia warstwa - zmodyfikowany container) ──
                Rectangle {
                    id: container
                    anchors.fill: parent
                    anchors.margins: 1 // Wsunięcie o kolejny 1px pod refleks
                    color: Colors.background
                    radius: 3 // Dopasowany promień (4 - 1)

                    // Zapobiega wychodzeniu elementów potomnych (contentu) poza zaokrąglone rogi
                    clip: true 

                    Item {
                        id: contentItem
                        anchors.fill: parent
                    }
                }
            }
        }
        }

    onOpenChanged: if (open)
        requestActivate()
}
