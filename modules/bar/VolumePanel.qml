import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.widgets
import qs.services as Services
import qs.theme

CustomPanel {
    id: topLevel

    property var devices: []

    function refreshDevices() {
        devices = Services.AudioService.outputDevices();
    }

    Item {
        width: 300
        height: mainCol.implicitHeight + 16

        Component.onCompleted: topLevel.refreshDevices()

        Connections {
            target: Services.AudioService
            function onSinkChanged() {
                topLevel.refreshDevices();
            }
        }

        ColumnLayout {
            id: mainCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 8
            }
            spacing: 2

            // ── HEADER ──
            RowLayout {
                id: headerRow
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                Layout.bottomMargin: 4

                Text {
                    text: "Sound"
                    color: Colors.foreground
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    Layout.fillWidth: true
                }

                Text {
                    text: Math.round(Services.AudioService.volume * 100) + "%"
                    color: Colors.foreground
                    font.weight: Font.Bold
                    font.pixelSize: 12
                }
            }

            RowLayout {
                id: sliderRow
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                Layout.bottomMargin: 4
                spacing: 8

                    Image {
                        Layout.alignment: Qt.AlignVCenter
                        source: Quickshell.shellDir + "/icons/volume-0-fill.svg"
                        sourceSize.width: 24
                        sourceSize.height: 24
                    }
                

                // Track
                Item {
                    id: sliderTrack
                    Layout.fillWidth: true
                    Layout.preferredHeight: 24

                    // Background
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 3
                        radius: 2
                        color: "#30ffffff"
                    }

                    // Fill
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * (Services.AudioService.muted ? 0 : Services.AudioService.volume)
                        height: 3
                        radius: 2
                        color: Colors.foreground
                        opacity: Services.AudioService.muted ? 0.3 : 1.0
                        Behavior on width {
                            NumberAnimation {
                                duration: 80
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 150
                            }
                        }
                    }

                    // Handle
Rectangle {
                        // Wyśrodkowanie pozycji suwaka względem jego własnego środka
                        x: (parent.width * Services.AudioService.volume) - (width / 2)
                        anchors.verticalCenter: parent.verticalCenter
                        width: 12
                        height: 12
                        radius: 6
                        color: Colors.foreground
                        
                        // Delikatny cień/obwódka dla lepszej widoczności
                        border.width: 1
                        border.color: "#20000000"

                        Behavior on x {
                            NumberAnimation { duration: 80 }
                        }
                    }

                    // Tick dots every 10% — below the track
                    Repeater {
                        model: 11
                        Rectangle {
                            x: parent.width * ((index) / 10) - width / 2
                            anchors.top: parent.top
                            anchors.topMargin: 20
                            width: 3
                            height: 3
                            radius: 2
                            color: (index / 10) <= (Services.AudioService.muted ? 0 : Services.AudioService.volume) ? Colors.foreground : Colors.inactive
                            Behavior on color {
                                ColorAnimation {
                                    duration: 80
                               }
                            }
                        }
                    }

                    // Mouse area
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => Services.AudioService.setVolume(mouse.x / width)
                        onPositionChanged: mouse => {
                            if (pressed)
                                Services.AudioService.setVolume(Math.max(0, Math.min(1, mouse.x / width)));
                        }
                        onWheel: wheel => Services.AudioService.changeVolume(wheel.angleDelta.y > 0 ? 0.02 : -0.02)
                    }
                }

                // NAPRAWIONO: anchors zmienione na Layout.alignment
                Image {
                    Layout.alignment: Qt.AlignVCenter
                    source: Quickshell.shellDir + "/icons/volume-3-fill.svg"
                    sourceSize.width: 24
                    sourceSize.height: 24
                }
            }
            
            Seperator{}
            
            // ── DEVICES ──
            Repeater {
                model: topLevel.devices

                delegate: Item {
                    id: deviceItem
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32 // Lekko zwiększona wysokość dla lepszego balansu

                    property bool active: modelData === Services.AudioService.sink
                    
                    // ── LOGIKA DETEKCJI TYPU URZĄDZENIA ──
                    property string deviceIcon: {
                        const name = (modelData.name || "").toLowerCase();
                        const desc = (modelData.description || "").toLowerCase();
                        console.log("XDD")
                        // Wykrywanie słuchawek / zestawów nagłownych
                        if (name.includes("headphone") || desc.includes("headphone") || 
                            name.includes("headset") || desc.includes("headset")) {
                            return Quickshell.shellDir + "/icons/headphones.svg";
                        }
                        
                        // Wykrywanie ekranów / wyjść TV / HDMI
                        if (name.includes("hdmi") || desc.includes("hdmi") || name.includes("tv")) {
                            return Quickshell.shellDir + "/icons/tv.svg";
                        }

                        // Domyślnie wraca do standardowego głośnika
                        return Quickshell.shellDir + "/icons/speaker.svg";
                    }
                    
                    Rectangle {
                        anchors.fill: parent
                        anchors.leftMargin: 2
                        anchors.rightMargin: 2
                        radius: 5 // Spójne zaokrąglenie z resztą systemu
                        color: deviceItem.active ? Colors.secondary : deviceArea.containsMouse ? Colors.hover : "transparent"
                        Behavior on color { ColorAnimation { duration: 150 } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 10

                            // 1. PO LEWEJ: Dynamiczna ikona (zależna od typu urządzenia)
                            Image {
                                source: deviceItem.deviceIcon // <── Dynamiczne źródło ikony
                                sourceSize.width: 14
                                sourceSize.height: 14
                                Layout.alignment: Qt.AlignVCenter
                                opacity: deviceItem.active ? 1.0 : 0.5
                                Behavior on opacity { NumberAnimation { duration: 150 } }
                            }
                            // 2. PO ŚRODKU: Nazwa urządzenia (wypełnia wolną przestrzeń)
                            Text {
                                text: deviceItem.modelData.description || deviceItem.modelData.name
                                color: deviceItem.active ? Colors.foreground : Colors.inactive
                                font.pixelSize: 12
                                font.weight: deviceItem.active ? Font.Medium : Font.Normal
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }

                            // 3. PO PRAWEJ: Zielona kropka statusu aktywnego wyjścia
                             Rectangle {
                                width: 5
                                height: 5
                                radius: 2.5

                                color: deviceItem.active ? Colors.green : Colors.active
                                

                                Layout.alignment: Qt.AlignVCenter
                                Behavior on opacity { NumberAnimation { duration: 150 } }
                            } 
                        }

                        MouseArea {
                            id: deviceArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Services.AudioService.setDefaultSink(deviceItem.modelData)
                        }
                    }
                }
            }

            Seperator{}

            // ── SOUND PREFERENCES ──
            Rectangle {
                height: 32
                Layout.fillWidth: true
                radius: 5
                color: "transparent"
                Behavior on color { ColorAnimation { duration: 150 } }

                RowLayout {
                    id: prefsLayout
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    spacing: 6
                    anchors.leftMargin: 12
                    
                    Image { 
                        source: Quickshell.shellDir + "/icons/sliders.svg"
                        sourceSize: Qt.size(12, 12)
                        opacity: prefsMa.containsMouse ? 1.0 : 0.6 
                    }
                    
                    Text {
                        text: "Sound Preferences"
                        color: prefsMa.containsMouse ? Colors.foreground : Colors.inactive
                        font.pixelSize: 10
                        font.weight: Font.Medium
                        Behavior on color { ColorAnimation { duration: 150 } }
                    }
                }

                MouseArea {
                    id: prefsMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: DesktopEntries.heuristicLookup("org.pulseaudio.pavucontrol").execute()
                }
            }
        }
    }
}
