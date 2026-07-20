import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import qs.widgets
import qs.services as Services
import qs.settings

CustomOsd {
    id: osdRoot
    
    ColumnLayout {
        id: mainLayout
        width: 300
        anchors.centerIn: parent
        spacing: 6
        
        Timer {
            id: hideOsdTimer
            interval: 1500
            repeat: false
            onTriggered: osdTriggered = false
        }

        Connections {
            target: Services.AudioService.sink ? Services.AudioService.sink.audio : null

            function onVolumeChanged() {
                osdTriggered = true;
                hideOsdTimer.restart();
            }

            function onMutedChanged() {
                osdTriggered = true;
                hideOsdTimer.restart();
            }
        }
        
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 2
            Layout.rightMargin: 2

            Text {
                text: Services.AudioService.sink ? (Services.AudioService.sink.description || Services.AudioService.sink.name) : "Brak urządzenia"
                color: Colors.foreground
                font.pixelSize: 12
                font.weight: Font.Medium
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text: Services.AudioService.muted ? "Mute" : Math.round(Services.AudioService.volume * 100) + "%"
                color: Colors.foreground
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Image {
                Layout.alignment: Qt.AlignVCenter
                source: Quickshell.shellDir + "/icons/volume-0-fill.svg"
                sourceSize.width: 22
                sourceSize.height: 22
            }

            Item {
                id: sliderTrack
                Layout.fillWidth: true
                Layout.preferredHeight: 24

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 3
                    radius: 2
                    color: "#30ffffff"
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width * (Services.AudioService.muted ? 0 : Services.AudioService.volume)
                    height: 3
                    radius: 2
                    color: Colors.foreground
                    opacity: Services.AudioService.muted ? 0.3 : 1.0
                    
                    Behavior on width { NumberAnimation { duration: 80 } }
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }

                Repeater {
                    model: 11
                    Rectangle {
                        x: sliderTrack.width * (index / 10) - width / 2
                        anchors.top: parent.top
                        anchors.topMargin: 18 // Zmniejszone z 20, by kropki nie uciekały na dół
                        width: 3
                        height: 3
                        radius: 1.5
                        color: (index * 10) <= (Services.AudioService.muted ? 0 : Math.round(Services.AudioService.volume * 100)) ? Colors.foreground : Colors.inactive
                        
                        Behavior on color { ColorAnimation { duration: 80 } }
                    }
                }
            }

            Image {
                Layout.alignment: Qt.AlignVCenter
                source: Quickshell.shellDir + "/icons/volume-3-fill.svg"
                sourceSize.width: 22
                sourceSize.height: 22
            }
        }
    }
}
