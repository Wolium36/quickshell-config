import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.UPower
import qs.services as Services
import qs.widgets
import qs.theme

CustomPanel {
    id: topLevel

   Item {
        width: 320
        height: mainLayout.implicitHeight + 24

        ColumnLayout {
            id: mainLayout
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 10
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
                    text: Services.BatteryService.percentage + "%"
                    font.weight: Font.Bold
                    color: Colors.foreground
                    font.pixelSize: 12
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                BatteryIcon {
                    percentage: 0
                    // Zakładam, że ikona potrzebuje jawnego koloru lub dopasowania jasności, jeśli była zbyt ciemna
                }
               
                Item {
                    id: sliderTrack
                    Layout.fillWidth: true
                    Layout.preferredHeight: 12 // Zmniejszono wysokość, by usunąć zbędny szum wokół paska

                    // Tło paska (Track)
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 4
                        radius: 2
                        color: "#20ffffff" // Lekko przyciemnione tło dla lepszego kontrastu z wypełnieniem
                    }

                    // Wypełnienie paska (Fill)
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * Math.min(Math.max(Services.BatteryService.percentage, 0), 100) / 100
                        height: 4
                        radius: 2
                        color: Colors.foreground
                        
                        Behavior on width {
                            NumberAnimation { duration: 150 } // Delikatnie wydłużony czas dla płynniejszego efektu
                        }
                    }

                    // UWAGA: Sekcja "Repeater z kropkami (Tick dots)" została usunięta, 
                    // ponieważ wprowadzała szum wizualny dla paska, który nie jest interaktywnym suwakiem.
                }

                BatteryIcon {
                    percentage: 100
                }
            }

            Seperator{}

            GridLayout {
                columns: 2
                rowSpacing: 6
                columnSpacing: 10
                Layout.fillWidth: true

                Text { text: "Source:"; color: Colors.inactive; font.pixelSize: 11 }
                Text { 
                    text: Services.BatteryService.isCharging == 1 ? "Power Adapter" : "Battery"
                    color: Colors.foreground; font.pixelSize: 11; font.weight: Font.Medium 
                }

                Text { text: "Condition:"; color: Colors.inactive; font.pixelSize: 11 }
                Text { 
                    text: Services.BatteryService.energyCapacity > 0 ? Math.round(Services.BatteryService.energyCapacity / 46.72 * 100) + "%" : "100%"
                    color: Colors.foreground; font.pixelSize: 11; font.weight: Font.Medium 
                }
            }

            Seperator{}

            Text {
                text: "Power Profile"
                color: Colors.foreground
                font.pixelSize: 10
                font.weight: Font.Bold
                Layout.bottomMargin: -2
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

               Repeater {
                    model: [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance]

                    delegate: Rectangle {
                        required property int modelData
                        Layout.fillWidth: true
                        height: 22
                        radius: 4
                        
                        // Sprawdzamy stan aktywny na podstawie enuma
                        property bool isActive: PowerProfiles.profile === modelData
                        color: isActive ? Colors.active : profMa.containsMouse ? Colors.hover : Colors.secondary 

                        // MouseArea przeniesiona na samą górę Rectangle, aby prawidłowo łapać kliknięcia na całym przycisku
                        MouseArea {
                            id: profMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: PowerProfiles.profile = modelData
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 4

                            Text {
                                // NAPRAWIONE: Usunięto anchors.centerIn, zastąpiono prawidłowym wyrównaniem Layoutu
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                                
                                text: PowerProfile.toString(modelData) 
                                font.pixelSize: 10
                                font.weight: parent.isActive ? Font.Bold : Font.Normal
                                color: parent.isActive ? "black" : "white" // Zmiana na czarny tekst, gdy tło robi się jasne (Colors.active)
                            }

                            // Mała kropka sygnalizująca stan po prawej stronie
                            Rectangle {
                                width: 4
                                height: 4
                                radius: 2
                                Layout.alignment: Qt.AlignVCenter
                                color: parent.parent.isActive ? Colors.green : Colors.active // Ukryta lub zielona, zależnie od stanu
                            }
                        }
                    }
                }
            }
        }
    }
}
