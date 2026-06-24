import Quickshell
import Quickshell.Widgets
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.theme

Rectangle {
    id: root
    height: 23
    
    // Zostawiamy 35, żeby tło (Colors.active) miało taki sam rozmiar jak inne ikony
    width: 35 
    radius: 5
    color: mouse.panel ? Colors.active : "transparent"

    // Układ nadrzędny (RowLayout) dociągnie sąsiadów bliżej, 
    // ignorując puste przestrzenie z wnętrza pliku SVG Bluetooth
    Layout.preferredWidth: width
    Layout.alignment: Qt.AlignVCenter
    Layout.leftMargin: -4
    Layout.rightMargin: -4

    Image {
        anchors.centerIn: parent
        source: Quickshell.shellDir + "/icons/bluetooth.svg"
        
        // Zwiększamy nieco rozmiar renderowania SVG, 
        // aby zniwelować puste marginesy zaszyte w pliku graficznym
        sourceSize.width: 20
        sourceSize.height: 20
        
        MouseArea {
            id: mouse
            anchors.fill: parent
            
            property bool panel: false
            hoverEnabled: true
            onClicked: panel = !panel

            cursorShape: Qt.PointingHandCursor

            BluetoothPanel {
                id: bluetoothPanel
                hoverTarget: root
                panelVisible: mouse.panel 
            }
        }
    }
}
