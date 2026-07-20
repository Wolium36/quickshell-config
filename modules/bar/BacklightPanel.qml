import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.widgets
import qs.services as Services
import qs.settings

CustomPanel {
    id: topLevel

    Item {
        width: 300
        height: mainCol.implicitHeight

        ColumnLayout {
            id: mainCol
            anchors.fill: parent
            spacing: 10

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "Backlight"
                    color: Colors.foreground
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: Math.round(Services.Backlight.percentage * 100) + "%"
                    color: Colors.foreground
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }
            }

            RowLayout {
                id: sliderRow
                Layout.fillWidth: true
                spacing: 15

                Image {
                    Layout.alignment: Qt.AlignVCenter
                    source: Quickshell.shellDir + "/icons/brightness-low-fill.svg"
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

                    Rectangle {
                        x: (parent.width * Services.Backlight.percentage) - (width / 2)
                        anchors.verticalCenter: parent.verticalCenter
                        width: 12
                        height: 12
                        radius: 6
                        color: Colors.foreground
                        
                        border.width: 1
                        border.color: "#20000000"

                        Behavior on x {
                            NumberAnimation { duration: 80 }
                        }
                    }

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

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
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
