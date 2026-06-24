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

    Item {
        width: 300
        height: mainCol.implicitHeight + 16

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
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                Layout.bottomMargin: 4

                Text {
                    text: "Backlight"
                    color: Colors.foreground
                    font.pixelSize: 14
                    font.weight: 700
                    Layout.fillWidth: true
                }

                Text {
                    text: Math.round(Services.Backlight.percentage * 100) + "%"
                    color: Colors.foreground
                    font.pixelSize: 12
                }
            }

            // ── SLIDER ROW ──
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                Layout.bottomMargin: 4
                spacing: 8

                // Ikona jasności - niska
                Image {
                    Layout.alignment: Qt.AlignVCenter
                    source: Quickshell.shellDir + "/icons/brightness-low-fill.svg"
                    sourceSize.width: 22
                    sourceSize.height: 22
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
                        width: parent.width * Services.Backlight.percentage 
                        height: 3
                        radius: 2
                        color: Colors.foreground
                        Behavior on width {
                            NumberAnimation {
                                duration: 80
                            }
                        }
                    }

                    // Handle
Rectangle {
                        // Wyśrodkowanie pozycji suwaka względem jego własnego środka
                        x: (parent.width * Services.Backlight.percentage) - (width / 2)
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
                            x: parent.width * (index / 10) - width / 2
                            anchors.top: parent.top
                            anchors.topMargin: 20
                            width: 3
                            height: 3
                            radius: 2
                            color: index / 10 <= Services.Backlight.percentage ? Colors.foreground : Colors.inactive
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
                        // NAPRAWIONO: Odwołania do Services.Backlight zamiast AudioService
                        onClicked: mouse => Services.Backlight.setPercentage(mouse.x / width)
                        onPositionChanged: mouse => {
                            if (pressed)
                                Services.Backlight.setPercentage(Math.max(0, Math.min(1, mouse.x / width)));
                        }
                        onWheel: wheel => {
                            var delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                            Services.Backlight.setPercentage(Math.max(0, Math.min(1, Services.Backlight.percentage + delta)));
                        }
                    }
                }

                // Ikona jasności - wysoka
                Image {
                    Layout.alignment: Qt.AlignVCenter
                    source: Quickshell.shellDir + "/icons/brightness-high-fill.svg"
                    sourceSize.width: 22
                    sourceSize.height: 22
                }
            }
        }
    }
}
