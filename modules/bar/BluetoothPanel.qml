import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Wayland
import qs.widgets
import qs.settings

CustomPanel {
    id: topLevel 

    property var bluetoothAdapter: Bluetooth.defaultAdapter
    property var bluetoothDevices: bluetoothAdapter ? bluetoothAdapter.devices : []
    property bool bluetoothOn: true
    
    // Funkcja dostępna globalnie dla pod-komponentów przez topLevel.getBluetoothIcon()
    function getBluetoothIcon(icon) {
        switch(icon) {
            case "audio-headset": return ""
            case "audio-card": return ""
            case "input-keyboard": return ""
            case "input-mouse": return ""
            default: return ""
        }
    }

    Item {
        width: 400
        height: mainCol.implicitHeight + 24

        Process { id: bluetoothProc }

        ColumnLayout {
            id: mainCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 12
            }
            spacing: 12
            
            // ── NAGŁÓWEK SEKCI ──
            RowLayout {
                Layout.fillWidth: true
                
                Text {
                    text: "Bluetooth"
                    font.weight: Font.Bold
                    color: "white"
                    font.pixelSize: 14
                    Layout.fillWidth: true
                }

                Image{
                    Layout.alignment: Qt.AlignVCenter
                    source: Quickshell.shellDir + "/icons/refresh.svg"
                    opacity: refreshArea.containsMouse ?  1 : 0.4
                    sourceSize.width: 20
                    sourceSize.height: 20
                    
                    MouseArea {
                        id: refreshArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                                                    onClicked: {
                                if (bluetoothAdapter) {
                                    bluetoothAdapter.discoverable = !bluetoothAdapter.discoverable
                                }
                            }
                    }

                    Behavior on opacity { NumberAnimation { duration: 100 } }
                }

                
                Rectangle {
                    width: 36
                    height: 20
                    radius: 10
                    color: bluetoothOn ? Colors.green : Colors.red
                    Layout.alignment: Qt.AlignVCenter

                    Rectangle {
                        x: bluetoothOn? 17 : 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        radius: 8
                        color: "white"

                        Behavior on x {
                            NumberAnimation {
                                duration: 150
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bluetoothOn = !bluetoothOn
                    }
                }
            }
            
            // ── SEKCJA: SPAROWANE URZĄDZENIA ──
            Loader {
                Layout.fillWidth: true
                source: "PairedDevices.qml"
            }

            // Nagłówek sekcji niesparowanych
            // ── SEKCJA: DOSTĘPNE URZĄDZENIA (ScrollView) ──
            Loader {
                Layout.fillWidth: true
                source: "UnpairedDevices.qml"
            }
        }
    }
}
