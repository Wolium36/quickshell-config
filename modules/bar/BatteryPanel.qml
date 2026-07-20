import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.UPower
import qs.services as Services
import qs.widgets
import qs.settings

CustomPanel {
    id: topLevel

   Item {
        width: 290
        height: mainCol.implicitHeight

        ColumnLayout {
            id: mainCol
            anchors.fill: parent
            spacing: 12

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "Battery"
                    font.weight: Font.Medium
                    color: Colors.foreground
                    font.pixelSize: 12
                    Layout.fillWidth: true
                }

                Text {
                    text: Services.BatteryService.percentage + "%"
                    font.weight: Font.Medium
                    color: Colors.foreground
                    font.pixelSize: 12
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                BatteryIcon {
                    percentage: 0
                }
               
                Item {
                    id: sliderTrack
                    Layout.fillWidth: true
                    Layout.preferredHeight: 12

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 4
                        radius: 2
                        color: "#20ffffff"
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * Math.min(Math.max(Services.BatteryService.percentage, 0), 100) / 100
                        height: 4
                        radius: 2
                        color: Colors.foreground
                        
                        Behavior on width {
                            NumberAnimation { duration: 150 }
                        }
                    }
                }

                BatteryIcon {
                    percentage: 100
                }
            }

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

                        property bool isActive: PowerProfiles.profile === modelData
                        color: isActive ? Colors.active : profMa.containsMouse ? Colors.hover : Colors.secondary 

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
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                                
                                text: PowerProfile.toString(modelData) 
                                font.pixelSize: 11
                                font.weight: parent.isActive ? Font.Bold : Font.Normal
                                color: parent.isActive ? "black" : "white"
                            }

                            Rectangle {
                                width: 4
                                height: 4
                                radius: 2
                                Layout.alignment: Qt.AlignVCenter
                                color: parent.parent.isActive ? Colors.green : Colors.active
                            }
                        }
                    }
                }
            }
        }
    }
}
