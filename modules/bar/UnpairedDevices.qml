import Quickshell
import QtQuick
import QtQuick.Controls
import Quickshell.Bluetooth
import Quickshell.Widgets

WrapperItem{
    ScrollView{
                width: 380
                height: 200
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                ScrollBar.vertical.policy: ScrollBar.AlwaysOff
                Column{
                width: 380
                height: 200
                spacing: 10
                Repeater {
                    model: bluetoothDevices

                    delegate: Rectangle {
                        width: parent.width
                        visible: !modelData.paired ? true : false
                        height: 20
                        color: "transparent"
                    
                        Row{
                            spacing: 5
                            
                            Rectangle{
                                anchors.top: parent.top
                                anchors.topMargin: -3
                                width: 20
                                height: 20
                                color: "#404040"
                                radius: 100
                                
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: ""
                                    color: "white"
                                    font.pixelSize: 13
                                }                    
                            }
                            
                            Text {
                                text: modelData.name
                                color: "white"
                                font.pixelSize: 13
                            }
                        }

                        Row{
                            anchors.right: parent.right
                            spacing: 5
                            
                            Rectangle{
                                    anchors.top: parent.top
                                    width: modelData.connected ? 90 : 80
                                    height: 25
                                    radius: 999
                                    color: "#A0252525"

                                    Text{
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: modelData.connected ? "Disconnect" : "Connect"
                                        color: "white"
                                        font.pixelSize: 13
                                    }
                                }
                            }
                        }
                    }
                }
            }
}
