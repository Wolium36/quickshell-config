import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.services as Services
import qs.theme

PopupWindow {
    id: volume
    visible: volumeOsd

    anchor.window: osd

    anchor.rect.x: Screen.width / 2 - (250 / 2)
    anchor.rect.y: 60

    implicitWidth: 280
    implicitHeight: 300

    color: "transparent"

    Timer {
        id: hideOsdTimer
        interval: 1500
        repeat: false
        onTriggered: volumeOsd = false
    }

    Connections {
        target: Services.AudioService.sink?.audio

        function onVolumeChanged() {
            volumeOsd = true;
            hideOsdTimer.restart();
        }
    }
    
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        height: 50
        width: 280

        border.width: 2
        border.color: Colors.border

        radius: 5

        color: Colors.behind

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            height: 50
            width: 280

            radius: 5

            color: Colors.background

            Row {
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 20

                Image {
                    anchors.verticalCenter: parent.verticalCenter
                    source: Quickshell.shellDir + Services.AudioService.icon

                    sourceSize.width: 27
                    sourceSize.height: 27
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.topMargin: -20
                    width: 160
                    height: 5

                    color: "#B0252525"
                    radius: 5

                    Rectangle {
                        anchors.left: parent.left
                        width: Services.AudioService.volume * 160
                        height: 5
                        radius: 5
                        color: "#ffffff"  // ← brak koloru = niewidoczny
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round(Services.AudioService.volume * 100)
                    color: Colors.foreground
                    font.pixelSize: 14
                    font.weight: 500
                }
            }
        }
    }
}
