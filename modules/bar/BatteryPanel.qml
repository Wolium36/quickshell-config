import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.UPower
import qs.widgets
import qs.theme

CustomPanel {
    id: topLevel

    //property real percentage: Math.round(UPower.displayDevice.percentage * 100)
    property real percentage: 67
    property int isCharging: UPower.displayDevice.state
    property real energyCapacity: UPower.displayDevice.energyCapacity

    property var profileNames: ({
            [UPower.PowerSave]: "Power Save",
            [UPower.Balanced]: "Balanced",
            [UPower.Performance]: "Performance"
        })

   Item {
        width: 260
        height: mainLayout.implicitHeight + 24

        ColumnLayout {
            id: mainLayout
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 14
            }
            spacing: 12

            // ── NAGŁÓWEK I PROCENTY ──
            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "Battery"
                    font.weight: Font.Bold
                    color: Colors.foreground
                    font.pixelSize: 14
                    Layout.fillWidth: true
                }

                Text {
                    text: percentage + "%"
                    font.weight: Font.Bold
                    color: Colors.foreground
                    font.pixelSize: 12
                }
            }

            // ── PASEK POSTĘPU BATERII ──
            Rectangle {
                Layout.fillWidth: true
                height: 6
                radius: 3
                color: Colors.secondary

                Rectangle {
                    width: parent.width * (topLevel.percentage / 100)
                    height: parent.height
                    radius: 3
                    color: Colors.foreground

                    Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: 200 } }
                }
            }

            // Rozdzielacz sekcji
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#25ffffff"
                Layout.topMargin: 2
                Layout.bottomMargin: 2
            }

            // ── SZCZEGÓŁY INFORMACYJNE ──
            GridLayout {
                columns: 2
                rowSpacing: 6
                columnSpacing: 10
                Layout.fillWidth: true

                // Źródło zasilania
                Text { text: "Source:"; color: Colors.inactive; font.pixelSize: 11 }
                Text { 
                    text: isCharging == 1 ? "Power Adapter" : "Battery"
                    color: Colors.foreground; font.pixelSize: 11; font.weight: Font.Medium 
                }

                // Kondycja baterii
                Text { text: "Condition:"; color: Colors.inactive; font.pixelSize: 11 }
                Text { 
                    // Bezpieczne dzielenie w przypadku braku odczytu pojemności fabrycznej
                    text: energyCapacity > 0 ? Math.round(energyCapacity / 46.72 * 100) + "%" : "100%"
                    color: Colors.foreground; font.pixelSize: 11; font.weight: Font.Medium 
                }
            }

            // Rozdzielacz sekcji
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#25ffffff"
                Layout.topMargin: 2
                Layout.bottomMargin: 2
            }

            // ── SEKCJA: PROFILE ZASILANIA ──
            Text {
                text: "Power Profile"
                color: Colors.inactive
                font.pixelSize: 10
                font.weight: Font.Bold
                Layout.bottomMargin: -2
            }

RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: [UPower.PowerSaver, UPower.Balanced, UPower.Performance]

                    delegate: Rectangle{
                        required property int modelData
                        Layout.fillWidth: true
                        height: 22
                        radius: 4
                        
                        // Sprawdzamy stan aktywny na podstawie enuma
                        property bool isActive: UPower.profile === modelData
                        color: isActive ? "white" : profMa.containsMouse ? "#35ffffff" : "#15ffffff"

                        Text {
                            anchors.centerIn: parent
                            // Jeśli słownik ma mapowanie używamy go, w przeciwnym wypadku wbudowane toString()
                            text: profileNames[modelData] ? profileNames[modelData] : "XDD"
                            font.pixelSize: 10
                            font.weight: isActive ? Font.Bold : Font.Normal
                            color: isActive ? "black" : "white"
                        }

                        MouseArea {
                            id: profMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            
                            // Bezpośrednie przypisanie nowej wartości enuma
                            onClicked: UPower.profile = modelData
                        }
                    }
                }
            }
        }
    }
}
