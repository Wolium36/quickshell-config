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

    property var devices: []

    function refreshDevices() {
        devices = Services.AudioService.outputDevices();
    }

    Rectangle {
        color: "transparent"
        width: 300
        height: mainCol.implicitHeight 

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
                bottom: parent.bottom
            }
            spacing: 10

            RowLayout {
                id: headerRow
                Layout.fillWidth: true


                Text {
                    Layout.fillWidth: true
                    text: "Sound"
                    color: Colors.foreground
                    font.weight: Font.Medium
                    font.pixelSize: 12
                }

                Text {
                    text: Math.round(Services.AudioService.volume * 100) + "%"
                    color: Colors.foreground
                    font.weight: Font.Medium
                    font.pixelSize: 12
                }
            }

            RowLayout {
                id: sliderRow
                Layout.fillWidth: true
                spacing: 15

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

                    Rectangle {
                        x: (parent.width * Services.AudioService.volume) - (width / 2)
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

                Image {
                    Layout.alignment: Qt.AlignVCenter
                    source: Quickshell.shellDir + "/icons/volume-3-fill.svg"
                    sourceSize.width: 22
                    sourceSize.height: 22
                }
            }
            
            ColumnLayout{
                spacing: 10
                
                Repeater {
                    model: topLevel.devices

                    delegate: Item {
                        id: deviceItem
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 16

                        property bool active: modelData === Services.AudioService.sink
                        
                        property string deviceIcon: {
                            const name = (modelData.name || "").toLowerCase();
                            const desc = (modelData.description || "").toLowerCase();

                            if (name.includes("headphone") || desc.includes("headphone") || 
                                name.includes("headset") || desc.includes("headset")) {
                                return Quickshell.shellDir + "/icons/headphones.svg";
                            }
                            
                            if (name.includes("hdmi") || desc.includes("hdmi") || name.includes("tv")) {
                                return Quickshell.shellDir + "/icons/tv.svg";
                            }

                            return Quickshell.shellDir + "/icons/speaker.svg";
                        }
                        
                        Rectangle {
                            anchors.fill: parent
                            radius: 5 
                            color:"transparent"
                            Behavior on color { ColorAnimation { duration: 150 } }

                            RowLayout {
                                anchors.fill: parent
                                spacing: 10

                                Image {
                                    source: deviceItem.deviceIcon 
                                    sourceSize.width: 14
                                    sourceSize.height: 14
                                    Layout.alignment: Qt.AlignVCenter
                                    opacity: deviceItem.active ? 1.0 : 0.5
                                    Behavior on opacity { NumberAnimation { duration: 150 } }
                                }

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
            }    
                    
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: prefsLayout.implicitHeight
                
                RowLayout {
                    id: prefsLayout
                    anchors.fill: parent
                    spacing: -18
                        
                    Image { 
                        source: Quickshell.shellDir + "/icons/sliders.svg"
                        sourceSize: Qt.size(12, 12)
                        opacity: prefsMa.containsMouse ? 1.0 : 0.6 
                    }
                    
                    Text {
                        text: "Sound Preferences"
                        color: prefsMa.containsMouse ? Colors.foreground : Colors.inactive
                        font.pixelSize: 11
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
