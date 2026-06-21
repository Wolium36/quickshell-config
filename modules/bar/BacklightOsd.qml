import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import qs.widgets
import qs.services as Services
import qs.theme

CustomOsd {
    id: osdRoot

    // Przechowuje informację, co ostatnio zmieniano ("audio" lub "brightness")
    property string osdMode: "audio"

    ColumnLayout {
        width: 300
        anchors.centerIn: parent
        spacing: 6
        
        Timer {
            id: hideOsdTimer
            interval: 1500
            repeat: false
            onTriggered: osdTriggered = false
        }

        // --- NASŁUCHIWANIE DŹWIĘKU ---
        Connections {
            target: Services.AudioService.sink ? Services.AudioService.sink.audio : null

            function onVolumeChanged() {
                osdMode = "audio";
                osdTriggered = true;
                hideOsdTimer.restart();
            }
        }

        // --- NASŁUCHIWANIE JASNOŚCI MONITOROÓW ---
        Connections {
            target: Services.Backlight

            function onCurrBrightnessChanged() {
                osdMode = "brightness";
                osdTriggered = true;
                hideOsdTimer.restart();
            }
        }
        
        // --- NAGŁÓWEK (NAZWA I PROCENTY) ---
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 2
            Layout.rightMargin: 2

Text {
                text: osdMode === "audio" 
                    ? (Services.AudioService.sink ? (Services.AudioService.sink.description || Services.AudioService.sink.name) : "Brak urządzenia")
                    : Services.Backlight.monitorName // <- TUTAJ zmienione z "Jasność monitora"
                color: Colors.foreground
                font.pixelSize: 12
                font.weight: Font.Medium
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text: osdMode === "audio"
                    ? (Services.AudioService.muted ? "Mute" : Math.round(Services.AudioService.volume * 100) + "%")
                    : Math.round(Services.Backlight.percentage * 100) + "%"
                color: (osdMode === "audio" && Services.AudioService.muted) ? Colors.red : Colors.foreground
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }

        // --- PASEK POSTĘPU ---
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Image {
                Layout.alignment: Qt.AlignVCenter
                source: 
                    Quickshell.shellDir + "/icons/brightness-low-fill.svg" // upewnij się, że masz taką ikonę
                sourceSize.width: 24
                sourceSize.height: 24
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 24

                // Tło paska
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 3
                    radius: 2
                    color: "#30ffffff"
                }

                // Wypełnienie paska
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width * Services.Backlight.percentage
                    height: 3
                    radius: 2
                    color: Colors.foreground
                    Behavior on width { NumberAnimation { duration: 80 } }
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }

                // Kropki (Ticki) co 10%
                Repeater {
                    model: 11
                    Rectangle {
                        x: parent.width * (index / 10) - width / 2
                        anchors.top: parent.top
                        anchors.topMargin: 20
                        width: 3
                        height: 3
                        radius: 2
                        color: {
                            let currentPct = osdMode === "audio"
                                ? (Services.AudioService.muted ? 0 : Math.round(Services.AudioService.volume * 100))
                                : Math.round(Services.Backlight.percentage * 100);
                            return (index * 10) <= currentPct ? Colors.foreground : Colors.inactive;
                        }
                        Behavior on color { ColorAnimation { duration: 80 } }
                    }
                }
            }

            Image {
                Layout.alignment: Qt.AlignVCenter
                source: Quickshell.shellDir + "/icons/brightness-high-fill.svg" // upewnij się, że masz taką ikonę
                sourceSize.width: 24
                sourceSize.height: 24
            }
        }
    }
}
