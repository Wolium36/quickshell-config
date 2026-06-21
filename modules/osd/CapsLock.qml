import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.services as Services
import qs.theme


    // CapsLock OSD
    PopupWindow {
        id: capsOsd
        visible: capsVisible
        anchor.window: osd
        anchor.rect.x: Screen.width / 2 - (250 / 2)
        anchor.rect.y: 60
        implicitWidth: 280
        implicitHeight: 300
        color: "transparent"

        property bool capsVisible: false
        property bool capsLock: false

        Timer {
            id: hideCapsTimer
            interval: 1500
            repeat: false
            onTriggered: capsOsd.capsVisible = false
        }

        // Timer {
        //     interval: 300
        //     repeat: true
        //     running: true
        //     triggeredOnStart: true
        //     onTriggered: capsProc.running = true
        // }


        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            height: 50
            width: 280
            border.width: 2
            border.color: Colors.border
            radius: 5
        Process {
            id: capsProc
            command: ["bash", "-c", "hyprctl devices | awk '/capsLock/{print $2; exit}'"]
            stdout: SplitParser {
                onRead: data => {
                    var newState = data.trim() === "yes"
                    if (newState !== capsOsd.capsLock) {
                        capsOsd.capsLock = newState
                        capsOsd.capsVisible = true
                        hideCapsTimer.restart()
                    }
                }
            }
        }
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
                    spacing: 16

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "⇪"
                        color: Colors.foreground
                        font.pixelSize: 22
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Caps Lock"
                        color: Colors.foreground
                        font.pixelSize: 14
                        font.weight: Font.Medium
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40; height: 20; radius: 10
                        color: capsOsd.capsLock ? Colors.green : Colors.red
                        Behavior on color { ColorAnimation { duration: 10 } }

                        Rectangle {
                            x: capsOsd.capsLock ? 22 : 2
                            anchors.verticalCenter: parent.verticalCenter
                            width: 16; height: 16; radius: 8
                            color: Colors.white
                            Behavior on x { NumberAnimation { duration: 10; easing.type: Easing.OutCubic } }
                        }
                    }
                }
            }
        }
}
